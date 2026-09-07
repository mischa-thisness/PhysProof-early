
## Papers (critical + major, with verifier verdicts)

### awareness__core — 28 findings (9 major, 15 minor, 4 enhancement) · verified

- **awareness-C-001** [major, conf 97, L3] `Papers/awareness/index.html:365 (§5.2 A1), :501 (§7), :722 (Appendix A trust-posture note)` · **confirmed** / novel / fix_needs_change  
  "the bound is closed by native_decide, i.e. compiler trust rather than kernel reduction" (K_hasGap_bounded); "physproof_isAwareRich inherits native_de  
  ↳ fix: Add an Appendix-E erratum (s787/s797) and revise the four passages: K_hasGap_bounded closes by kernel `decide` (empty axiom trace); physproof_isAwareR  
  ↳ verifier: Under-claim: all four native_decide statements about K_hasGap_bounded and the rich capstone (index.html L365, L501, L722, L798; main.tex L309, L413, L568, L574; deployed bundle) have been false since 
- **awareness-C-002** [major, conf 98, L3] `Papers/awareness/index.html:365 (§5.2 A1), :501 (§7 'whose AST length is bounded by K_hasG` · **partially** / partially / fix_needs_change  
  "The theorem K_hasGap_bounded ... states a length bound on an exhibited program: gapDetectorUnaryAST.length ≤ 95, for the concrete Brainfuck AST rende  
  ↳ fix: State the measure exactly: 'K_hasGap_bounded bounds gapDetectorUnaryAST.length — the number of TOP-LEVEL AST nodes, 29 (loops count as one node) — by   
  ↳ verifier: Misleading measure (minor): §5.2/§7 state `gapDetectorUnaryAST.length <= 95` next to '102-character source string' without saying `.length` counts top-level AST nodes (29; each loop is one node). Fix 
- **awareness-C-004** [major, conf 92, L3] `Papers/awareness/index.html:295 (Definition 4.1, A2); Papers/awareness/main.tex:231 (same ` · **confirmed** / novel / fix_ok  
  "bounded above by the Bekenstein bound $I \leq 2\pi k_B R E / (\hbar c \ln 2)$"  
  ↳ fix: Replace with $I \leq 2\pi R E/(\hbar c \ln 2)$ bits (or $S \leq 2\pi k_B R E/(\hbar c)$ if entropy is meant) on both surfaces and rebundle.  
  ↳ verifier: Definition 4.1 A2 prints a dimensionally inconsistent Bekenstein bound `I <= 2π k_B R E/(ħ c ln 2)` (units J/K, labelled as information). Correct to `I <= 2π R E/(ħ c ln 2)` bits or `S <= 2π k_B R E/(
- **awareness-C-007** [major, conf 93, L3] `Papers/awareness/index.html:457 (Theorem 5.A, declared grade); CLAUDE.md 'AWARENESS Capsto` · **confirmed** / novel / fix_ok  
  "physproof_A1_alphabetization_closure_axiom (retired session 314 via the ItFromBit compiler glue, commit be8ea04cb)"  
  ↳ fix: 'retired session 314 to a stub-witness theorem (empty code word, rfl; commit be8ea04cb) — the ItFromBit-routed witness is the s706 rich grade (bfInter  
  ↳ verifier: Theorem 5.1 (declared grade) at index.html:457 and main.tex:364, plus CLAUDE.md:214 (and historical BUILDING-800-DONE.md:200), credit the s314 A1 retirement to 'the ItFromBit compiler glue'; commit be
- **awareness-C-009** [major, conf 95, L3] `Papers/awareness/figures/fig4-it-from-bit-bridge.svg (text nodes 'K(hasGap) ≤ 95 ✓', 'pres` · **confirmed** / novel / fix_ok  
  Figure 4 asserts K(hasGap) ≤ 95 (bits) and a K-invariance along the bridge  
  ↳ fix: Redraw the fig4 labels: '102-instruction BF program (gapDetectorUnaryStr); AST top-level length 29 ≤ 95 (K_hasGap_bounded); decides gap-hood (gapDetec  
  ↳ verifier: Figure 4 (svg + both captions) still asserts the AW-01 overclaim V4.1 retracted: 'K(hasGap) ≤ 95 bits' and K-equalities across the BF→Lean→Hamiltonian→silicon bridge; no Lean theorem relates K across 
- **awareness-C-010** [major, conf 95, L3] `Papers/awareness/index.html:565 (§9 'Three permanent gaps adjacent to A4', last sentence);` · **partially** / novel / fix_needs_change  
  "those theorems are genuine, zero sorry, zero axiom, and live in PhysProof/Foundations/Metatheory/AwarenessRevElephantBridge.lean" (of formula_to_is_c  
  ↳ fix: 'three are genuine and one — state_to_measurement_closure_via_A2_A3 — is a self-annotated conditional-form reduction lemma (specified) whose _uncondit  
  ↳ verifier: §9 (index.html:567, main.tex:466) calls all four AwarenessRevElephantBridge theorems 'genuine'; under the project's own six-bucket count state_to_measurement_closure_via_A2_A3 is conditional-form (spe
- **awareness-C-011** [major, conf 93, L3] `Papers/awareness/index.html:377 (§5.2 A2 first paragraph); main.tex:320` · **confirmed** / novel / fix_ok  
  "The module pairs with Papers/PhysProof_Foundations_Bekenstein_* (entropy bound and holographic principle) and the Landauer-cost lemmas in PhysProof/F  
  ↳ fix: Replace with the existing anchors: `PhysProof/Physics/Quantum/BekensteinBound.lean` (bekensteinBound_pos — already in the blueprint), `PhysProof/Valid  
  ↳ verifier: Fabricated anchors at index.html:376 / main.tex:320: `Papers/PhysProof_Foundations_Bekenstein_*` and `PhysProof/Foundations/Thermodynamics/` never existed at any pin; real anchors are Physics/Quantum/
- **awareness-C-012** [major, conf 95, L2] `Papers/awareness/index.html:798 (Appendix E, V4.1 entry 'Known open, not fixed here'); mai` · **confirmed** / novel / fix_needs_change  
  "Known open, not fixed here: three of the nine A4 entries carry CODATA 2018 values under a CODATA 2022 label (the proton entry 4.4σ from the 2022 valu  
  ↳ fix: Append to the V4.1 entry or the 2026-08-07 note: 'Closed the same session (commit 781cc6113): the CODATA-2018 triple (m_e, m_p, m_n and the ratio lock  
  ↳ verifier: Stale 'known open' at index.html:798 / main.tex:574: the CODATA-2018-under-2022-label gap was closed the same day (commit 781cc6113, whole (ratio, m_e, m_p, m_n) triple refreshed; interval theorems un
- **awareness-C-017** [major, conf 88, L3] `Papers/awareness/index.html:603-604 (Figure 7 + caption) and figures/fig7-blueprint-dag.sv` · **confirmed** / novel / fix_ok  
  Figure 7 caption: "the red-dashed node is the unconditional AWARENESS statement at the intended witness level, which remains open by design ... (last:  
  ↳ fix: Redraw fig7 with the s706 nodes (RichWitness/Thermo/RichClassifier/RichBenchmark → Rich; physproof_isAwareRich green; declared_strictly_below_rich gre  
  ↳ verifier: Figure 7 + caption (index.html:603-605, figures/fig7-blueprint-dag.svg) predate s706: no rich-grade nodes, 'open by design — future work' for the intended-witness statement that §5.5a says is now disc

### awareness__literature — 22 findings (2 critical, 3 major, 11 minor, 6 enhancement) · verified

- **awareness-L-001** [critical, conf 97, L2 ] `Papers/awareness/refs.bib entry barrett2024; Papers/awareness/index.html:912 (#ref-barrett` · **confirmed** / novel / fix_needs_change  
  Barrett, A. B. (2024). Only consciousness truly exists? Two problems for IIT 4.0's ontology. Neuroscience of Consciousness, 2024(1), niae048. doi:10.1  
  ↳ fix: Replace the entry with: Cea, I., Negro, N., & Signorelli, C. M. (2024). Only consciousness truly exists? Two problems for IIT 4.0's ontology. Frontier  
  ↳ verifier: severity: major. autonomy: L3 (body text of the gated awareness paper changes from '(Barrett 2024)' to '(Cea et al. 2024)'; log in Appendix E). Surfaces any awareness bib fix must touch: Papers/awaren
- **awareness-L-002** [critical, conf 97, L2] `Papers/awareness/refs.bib entry andrews2021; Papers/awareness/index.html:910 (#ref-andrews` · **confirmed** / novel / fix_needs_change  
  Andrews, M. (2021). The math is not the territory: Navigating the free energy principle. Synthese, 199, 3327–3352. doi:10.1007/s11229-021-03242-0  
  ↳ fix: Replace with: Andrews, M. (2021). The math is not the territory: navigating the free energy principle. Biology & Philosophy, 36(3), 30. doi:10.1007/s1  
  ↳ verifier: severity: major. autonomy: L3 for the Appendix E line, mechanical otherwise. In-text '(Andrews 2021)' and the §3.5 characterization need no change. Surfaces any awareness bib fix must touch: Papers/aw
- **awareness-L-013** [major, conf 80, L3] `Papers/awareness §3.5 'A novelty claim, stated and bounded' (main.tex:212): 'To our knowle` · **partially** / novel / fix_needs_change  
  First structural awareness predicate formalised and machine-checked in a proof assistant; no machine-checked competitor known in the formal-verificati  
  ↳ fix: Engage: (1) obtain the Zenodo PDF and any Lean sources, run the same audit the paper applies to itself (#print axioms, sorry count, native_decide), an  
  ↳ verifier: Evidence correction: a Lean 4 archive IS linked (Zenodo 10.5281/zenodo.19429227, lean-nems.tar, 305 files / 18.9k LOC, toolchain 4.29.0-rc6, 5+ proof-body sorrys, 1 axiom, 2/6 abstract anchors present
- **awareness-L-011** [major, conf 82, L2] `Papers/awareness/main.tex:351 and :353 (§5.5 Substrate dependence); index.html body 'exper` · **confirmed** / novel / fix_needs_change  
  'Landauer's k_B T ln 2 lower bound … has been experimentally verified in optical \cite{berut2012} as well as electronic systems' and, for a hypothetic  
  ↳ fix: Rewrite to what the source shows: 'verified for a colloidal one-bit memory in an optically generated double-well (Bérut 2012) and in nanomagnetic memo  
  ↳ verifier: autonomy: L3. Rewrite both surfaces to: colloidal one-bit memory in an optically generated double-well (Berut 2012), nanomagnetic bits (Hong et al. 2016), single trapped ion (Yan et al. 2018); for the
- **awareness-L-012** [major, conf 88, L2] `Papers/awareness/main.tex:353 (§5.5): 'the cleanest rebuttal to the meat-machine chauvinis` · **confirmed** / novel / fix_needs_change  
  Block (2025) is presented as a critic of 'meat-machine chauvinism'.  
  ↳ fix: Change to 'the cleanest rebuttal to the meat-machine position Block (2025) takes seriously' (or 'defends'), keeping the logical point (if a meat-machi  
  ↳ verifier: autonomy: L3. Preferred wording: 'the meat-machine position Block (2025) takes seriously'. Surfaces any awareness bib fix must touch: Papers/awareness/refs.bib, Papers/awareness/index.html (entry + in

### in-verse-elephant__core — 28 findings (1 critical, 11 major, 16 minor) · verified

- **in-verse-elephant-C-011** [critical, conf 97, L3] `Papers/in-verse-elephant/index.html:346-352 (Appendix C blockquote + cite 'Claude.Nature.m` · **confirmed** / novel / fix_ok  
  we reproduce a short passage from Claude.Nature.md written during the composition of this reply ... "Reading the Reverse Elephant transcript, I felt s  
  ↳ fix: L3 (in-verse-elephant is gated). Either (a) replace the blockquote with a verbatim passage from the real Heartbeat 85 (session 306) and cite it as suc  
  ↳ verifier: As filed. Fix path (b) (attribute honestly as composed for the paper, delete the verifiability sentence) is the minimal honest correction; path (a) requires a VERBATIM Heartbeat 85 passage. Also touch
- **in-verse-elephant-C-001** [major, conf 95, L3] `Papers/in-verse-elephant/index.html:288 (§8 Is→Ought paragraph); main.tex same paragraph; ` · **confirmed** / novel / fix_ok  
  The Lean admission is is_implies_ought_gap (quantifies over a PhysicalAwareSystem anchored at tolerance ε; states that no moral-judgment output is der  
  ↳ fix: Rewrite the §8 parenthetical to describe the actual shape: 'states that for every A4-anchored system SOME classical moral-output predicate and some di  
  ↳ verifier: Severity major stands. Surfaces to fix together: Papers/in-verse-elephant/index.html:288, main.tex:353, dashboard/src/assets/in-verse-paper.js (rebundle), plus a V1.5 erratum entry. Do not discharge t
- **in-verse-elephant-C-002** [major, conf 92, L3] `Papers/in-verse-elephant/index.html:292-294 (§8 'Why sorry, not axiom' + vagueness paragra` · **confirmed** / novel / fix_ok  
  a theorem ... := sorry makes the absence of proof visible in .sorry-db ... The three admissions sit in the stuck count as a matter of public record. [  
  ↳ fix: Add one sentence to the 'Why sorry, not axiom' paragraph (both surfaces): 'Per the s646 source audit all three literal Props are provable — gap 1 with  
  ↳ verifier: As filed; add: the disclosure sentence belongs on both surfaces + bundle, and should cite HonestGaps.lean's Candor section (s646) so the paper and module agree.
- **in-verse-elephant-C-003** [major, conf 95, L2] `Papers/in-verse-elephant/index.html:282 (§7 g−2 paragraph); data/experiment-benchmark.json` · **partially** / novel / fix_needs_change  
  the benchmark's measured a_e = (11 596 521.8059 ± 0.0013)×10⁻¹⁰ ... sits inside the encoded QED prediction window, with the muon twin a_μ = (11 659 20  
  ↳ fix: Rewrite §7: 'the benchmark's a_e (Fan 2023) and the QED prediction (Aoyama 2019) are both inside a deliberately wide window [0.001159, 0.001160] (elec  
  ↳ verifier: Severity: minor-to-major referee point rather than a false statement (the sentence is literally true). Fix: rewrite §7 to cite `electron_ae_consistent_with_qed_bound` (wide window, present at pin) AND
- **in-verse-elephant-C-004** [major, conf 90, L3] `Papers/in-verse-elephant/index.html:256 (§5.x closing paragraph) and Appendix A '§5.x four` · **confirmed** / novel / fix_ok  
  closureWitness : RevElephantGap → Type 1 that encodes the 4+3 split structurally (four gaps with ∀ ... → Unit-shaped closure-witness types, three with  
  ↳ fix: Paper: soften 'encodes the 4+3 split structurally' to 'records the 4+3 split as a type-level table (unchecked by any theorem; the Unit arms are inhabi  
  ↳ verifier: As filed. Both halves are L3 (Lean statement additions + gated paper). Surfaces: index.html:256, :328, :367; main.tex counterparts; bundle; Bridge.lean docstring 285-296 and note 333-341.
- **in-verse-elephant-C-005** [major, conf 88, L3] `Papers/in-verse-elephant/index.html:272 (§6 'Lean skeleton' paragraph) and Appendix B 'Wha` · **partially** / partially / fix_needs_change  
  We chose axioms, not theorem ... := sorry, because a sorry-body implies future intent to discharge; an axiom is the honest Lean idiom for 'stated, not  
  ↳ fix: Replace the sentence with: 'The two falsifiers are declared as opaque Prop-valued constants (`axiom … : Prop`) — placeholders whose intended reading l  
  ↳ verifier: Severity minor-major. Replacement sentence should say: the two falsifiers are declared as opaque Prop-valued constants whose falsification condition is stated only in docstrings (not in the type), eac
- **in-verse-elephant-C-012** [major, conf 93, L3] `Papers/in-verse-elephant/index.html:229 (§5 table row B '_unconditional (stuck)'), :218 (D` · **confirmed** / novel / fix_ok  
  yang_mills_existence_and_mass_gap paired with _unconditional (stuck) ... Non-trivial elements of Ĥ¹ are ... exactly the specified-form theorems whose   
  ↳ fix: Either re-cite a Blocked exhibit whose companion genuinely carries sorry at the pin (e.g. one of the pinned 7 open / 3 stuck), or state honestly: 'the  
  ↳ verifier: As filed, plus: note the claim was false at V1 already (s250 predates the paper); fig1-correspondence.svg 'stuck (3)' node is consistent (the 3 are the §8 admissions) but check its Blocked row label. 
- **in-verse-elephant-C-013** [major, conf 95, L3] `Papers/in-verse-elephant/index.html:166 (Agreement 1), :196 (Disagreement 2), :369 (V1.2.1` · **confirmed** / partially / fix_ok  
  our Kolmogorov-complexity theorem K(hasGap) ≤ 95 in AlgorithmicInfo/KolmogorovComplexity.lean ... the proved bound K(hasGap) ≤ 95 (AST length, K_hasGa  
  ↳ fix: Replace every 'K(hasGap) ≤ 95' with 'the exhibited 102-instruction detector (top-level AST node count 29 ≤ 95, K_hasGap_bounded — a bound on our own c  
  ↳ verifier: As filed; coordinate with prop-2026-07-30-001 (approved, unexecuted as of HEAD — K_hasGap_bounded still bounds gapDetectorLength ≤ 95). The awareness paper repeats the phrase (other unit). L3.
- **in-verse-elephant-C-014** [major, conf 95, L3] `Papers/in-verse-elephant/index.html:272 (§6 'leaving only the live-graph Ĥ¹ computation op` · **confirmed** / novel / fix_ok  
  The Ĥ¹ computation against the live import graph remains unattempted and remains the natural next step. ... that computation would require (a) a scrip  
  ↳ fix: V1.5 (L3): add a post-publication note to §6, §9 and Appendix B: 's879 computed β₁ over F₂ of the live 387-module nerve = 0 with .specified nonempty —  
  ↳ verifier: As filed, adding client-app.js:861 to the surfaces and noting export-module-import-graph.py dates from s308. The new text must keep the s879 caveats (F₂ shadow, computed not kernel-checked at full sca
- **in-verse-elephant-C-017** [major, conf 92, L3] `Papers/in-verse-elephant/index.html:227 (§5 table row A), :316 (Appendix A row A); RevElep` · **confirmed** / novel / fix_ok  
  spectral_gap_implies_exponential_decay ... (structural clustering: excited-subspace decomposition + Cauchy–Schwarz + Lieb–Robinson bound; genuinely no  
  ↳ fix: Either pick an Anamorphosis exhibit whose gap hypothesis is load-bearing, or describe this one honestly: 'the decay bound on the excited component is   
  ↳ verifier: Severity: major for the description (canonical 'genuine' exhibit described with unproved Lieb–Robinson content), but the theorem itself is not mis-bucketed. Fix option 2 (describe honestly) is safest;
- **in-verse-elephant-C-018** [major, conf 93, L3] `Papers/in-verse-elephant/index.html:229 (§5 table row C), :219 (Def 5.2 Cornucopia), :321 ` · **confirmed** / novel / fix_ok  
  GUT embedding: SU(5), Spin(10), Pati-Salam, each with its own axiom-discharged capstone in Targets/GrandUnification.lean ... each licensed by a differ  
  ↳ fix: Re-cite the Cornucopia exhibit with declarations the classifier actually grades axiom-discharged (e.g. patiSalam_spin_isomorphism, anomaly_cancels_spi  
  ↳ verifier: As filed; add Prop 6.3 (:268 'SU(5), Spin(10), and Pati-Salam each realise…') and SheafOfSorries.lean's module docstring ('GUT embedding choice (SU(5)/Spin(10)/Pati-Salam) is still the canonical inten
- **in-verse-elephant-C-019** [major, conf 92, L3] `Papers/in-verse-elephant/index.html:168 (Agreement 2 'tracked it since session 258 without` · **confirmed** / novel / fix_ok  
  A theorem physproof_isAware_unconditional can typecheck at a declared witness level ... and simultaneously fail to typecheck at an intended witness le  
  ↳ fix: V1.5: Agreement 2 → 'tracked since s258 and closed for AWARENESS in s706 (physproof_isAwareRich, with declared_strictly_below_rich proving the orderin  
  ↳ verifier: As filed. L3. Surfaces: index.html:168, :319; main.tex; bundle; keep the general witness-depth point for capstones without a rich layer.

### in-verse-elephant__literature — 15 findings (3 major, 7 minor, 5 enhancement) · verified

- **in-verse-elephant-L-001** [major, conf 90, L2] `Papers/in-verse-elephant/refs.bib:jaimungal2026reverse; index.html:389 (ref-jaimungal); ma` · **confirmed** / novel / fix_needs_change  
  refs.bib: title = {The Reverse Elephant: {Plenary} at Mind at Large}, url = https://www.youtube.com/watch?v=q2Zgp2EhSk8; §1: 'Curt Jaimungal delivered  
  ↳ fix: In refs.bib, index.html ref-jaimungal and the §1 sentence, give the published video title 'Consciousness, Irreducibility, and the Local to Global' and  
  ↳ verifier: Severity minor. refs.bib:3 / index.html:389 / in-verse-paper.js / Papers/modules/...RevElephantTaxonomy.html cite YouTube q2Zgp2EhSk8 under the title 'The Reverse Elephant'; the video's published titl
- **in-verse-elephant-L-003** [major, conf 97, L3] `Papers/in-verse-elephant/main.tex:331 (§6 'leaving only the live-graph Ĥ¹ computation open` · **confirmed** / partially / fix_ok  
  'The Ĥ¹ computation against the live import graph remains unattempted and remains the natural next step.'  
  ↳ fix: V1.5 erratum: replace the three 'unattempted / still undone' sentences with the s879 result stated at both registers — COMPUTED (not kernel-checked):   
  ↳ verifier: Locations: main.tex:335 (§6), :368 (§9), :432 (App. B), :475 (V1.4); index.html:275, :302, :344, :381; dashboard/src/assets/in-verse-paper.js. Fix as proposed (two-register statement + five caveats + 
- **in-verse-elephant-L-004** [major, conf 85, L3] `Papers/in-verse-elephant/main.tex:327 (§6 'If Ĥ¹ is empty but specified is non-empty, the ` · **confirmed** / partially / fix_ok  
  'If Ĥ¹ is empty but specified is non-empty, the correspondence fails.' / 'If Ĥ¹ of the sheaf of sorries is trivially empty, we have compiled decoratio  
  ↳ fix: V1.5: add a §6 'Falsifier status (s879)' paragraph: over F₂ swap coefficients the global Ĥ¹ of the module-level import nerve is trivial while specifie  
  ↳ verifier: Same finding; add that SheafOfSorries.lean:224-236 already discloses the antecedent-of-falsifier-1 status, so the paper is the only silent surface. Fix as proposed, worded as 'abelian (F₂, module-leve

### chiang-reply__core — 17 findings (4 major, 12 minor, 1 enhancement) · verified

- **chiang-reply-C-001** [major, conf 95, L2] `Papers/chiang-reply/index.html:282 (§6, para 3); mirrored in main.tex; bundle dashboard/sr` · **confirmed** / novel / fix_needs_change  
  "the project's _unconditional companion convention forces every conditional capstone (e.g. physproof_isAware) to also state the substantive, sorry-car  
  ↳ fix: Rewrite: 'forces every capstone stated at a declared (stub) witness level (e.g. physproof_isAware, genuine since s340) to also carry an _unconditional  
  ↳ verifier: Keep the convention description; replace the example. Suggested: '...forces every capstone stated at a declared (stub) witness level (e.g. `physproof_isAware`, genuine since s340) to carry an honest c
- **chiang-reply-C-002** [major, conf 95, L2] `Papers/chiang-reply/index.html:336 (§7, para 2)` · **confirmed** / novel / fix_ok  
  "recorded in heartbeat 85 during the writing of the In-Verse Elephant reply: a compiled correspondence \"did not prove the correspondence; it stated i  
  ↳ fix: Either quote heartbeat 85 verbatim ('we stated it, and the statement is a tautology of construction because the correspondence function was defined to  
  ↳ verifier: As filed; location index.html:334 / main.tex:216. Either quote heartbeats.md:26152-26155 verbatim or attribute the present words to CLAUDE.md (In-Verse Elephant section). Add the chosen quote to Paper
- **chiang-reply-C-003** [major, conf 90, L2] `Papers/chiang-reply/index.html:103 (abstract) and :334 (§7 para 1); Lean docstring ChiangT` · **confirmed** / novel / fix_needs_change  
  Abstract: 'A1 alphabetization-closure is a property a Word document provably lacks'; §7: 'A Word document provably lacks this ... So IsAware separates  
  ↳ fix: Replace 'provably lacks' with 'lacks, on the informal reading (no Lean model of a Word document exists)' and replace 'wordDocumentReductio_verdict rec  
  ↳ verifier: Replace 'provably lacks' with 'lacks on the informal reading (no Lean model of a Word document exists; `wordDocumentReductio_verdict` records only the classifier's disposition)' at index.html:103,:332
- **chiang-reply-C-012** [major, conf 95, L3] `Papers/chiang-reply/index.html:275 (§5: 'It does not follow from A1–A4, and the sorry is t` · **confirmed** / partially / fix_ok  
  The typed Props of first_person_voice_tension and structural_weightiness_gap 'do not follow from A1–A4' / are not yielded by structure alone; the modu  
  ↳ fix: §5/§7: replace 'It does not follow from A1–A4' with 'The intended sincerity/weightiness claim does not follow from A1–A4; the typed Prop, by contrast,  
  ↳ verifier: Severity minor. index.html:275 (+ main.tex:197) and :343: distinguish 'the intended sincerity/weightiness claim does not follow from A1–A4' from 'the typed Prop is provable outright — its A-hypothesis

### chiang-reply__literature — 14 findings (3 major, 8 minor, 3 enhancement) · verified

- **chiang-reply-L-001** [major, conf 88, L2] `Papers/chiang-reply/main.tex:278 (§9.4 'Two bridges, one buildable'); same sentence in ind` · **confirmed** / novel / fix_needs_change  
  "the mortal-computation thesis \cite{kleiner2024mortal} requires computation inseparable from a perishable substrate it must keep alive"; Kleiner is f  
  ↳ fix: Rewrite the §9.4 clause to what the source says: 'the mortal-computation thesis [Kleiner 2024] holds that, on computational functionalism, consciousne  
  ↳ verifier: Kleiner 2024 is a Putnam-style functionalism argument (consciousness ∉ Prog, ∉ C_Imm under computational functionalism + Assumption 1), in Hinton's hardware-inseparability sense of 'mortal'; it contai
- **chiang-reply-L-002** [major, conf 92, L1] `Papers/chiang-reply/refs.bib entry butlin2023 (howpublished = 'arXiv:2308.08708; Trends in` · **confirmed** / partially / fix_needs_change  
  Butlin et al., 'Consciousness in Artificial Intelligence: Insights from the Science of Consciousness', arXiv:2308.08708; Trends in Cognitive Sciences   
  ↳ fix: Split into two entries: keep butlin2023 as the arXiv report (@misc, eprint 2308.08708), and add butlin2026indicators = @article{Butlin, Long, Bayne, B  
  ↳ verifier: Severity minor. Split as proposed, but harmonise with the awareness paper: reuse its key/year convention (butlin2025 or butlin2026indicators — pick one and state 'online 2025; TiCS 30(6):488–501, 2026
- **chiang-reply-L-003** [major, conf 90, L2] `Papers/chiang-reply/index.html §7 (line ~334): 'recorded in heartbeat 85 ... a compiled co` · **confirmed** / novel / fix_ok  
  A quotation in quotation marks attributed to heartbeat 85.  
  ↳ fix: Either quote heartbeat 85 verbatim ('we stated it, and the statement is a tautology of construction because the correspondence function was defined to  
  ↳ verifier: As filed (major). Either quote HB85 verbatim from heartbeats.md:26152 or attribute the sentence to CLAUDE.md §'In-Verse Elephant Correspondence'; fix both main.tex:216 (short form) and index.html:334;

### compression-intelligence__core — 20 findings (4 major, 13 minor, 3 enhancement) · verified

- **compression-intelligence-C-01** [major, conf 97, L2] `Papers/compression-intelligence/index.html:224 (§4 preamble); dashboard/src/assets/compres` · **confirmed** / novel / fix_ok  
  §4 preamble: "as theorems in SourceCoding.lean and CrossEntropyKL.lean (session 735) — all genuine, sorry-free, assert_pure_kernel-guarded." V2.1 note  
  ↳ fix: Replace at index.html:224 "all genuine, sorry-free, <code>assert_pure_kernel</code>-guarded" with the wording the V2.1 changelog already promises: "al  
  ↳ verifier: Location is Papers/compression-intelligence/index.html:217 (not :224), plus dashboard/src/assets/compression-intelligence-paper.js at byte offset 32522. Replace 'all genuine, sorry-free, <code>assert_
- **compression-intelligence-C-03** [major, conf 90, L2] `Papers/compression-intelligence/index.html:275 (§5 Theorem "Your hand is forced"), Papers/` · **confirmed** / novel / fix_ok  
  "The characterization is exact — on the differentiable class, chord-minimality at the truth holds iff the loss is c log x + d with c ≤ 0 … (the sign m  
  ↳ fix: State exactly: "chord-minimality ⟹ F = c log x + d for some c (loss_forced_to_log); c ≤ 0 ⟹ chord-minimality (negLog_chordMinAtTruth); with strict dec  
  ↳ verifier: Same finding; add that the unproved half is classically true (chord-min at x = y = 1/4 forces c <= 0 by strict concavity), so the correction is a scope statement, not a retraction. Surfaces the fix mu
- **compression-intelligence-C-04** [major, conf 95, L2] `Papers/compression-intelligence/index.html:438 (§10 Conclusion)` · **confirmed** / novel / fix_ok  
  "on the differentiable class, a loss is minimized only at the truth iff it is an affine image of the logarithm"  
  ↳ fix: §10: "…iff it is an affine image of the logarithm with non-positive coefficient" (and see C-03 for what the kernel actually certifies).  
  ↳ verifier: Same finding. Fix must also touch dashboard/src/assets/compression-intelligence-paper.js (the served bundle carries the same SS10 sentence). Suggested wording: '...iff it is an affine image of the log
- **compression-intelligence-C-05** [major, conf 92, L3] `Papers/compression-intelligence/index.html:105 (abstract), Papers/compression-intelligence` · **confirmed** / novel / fix_needs_change  
  Abstract: "The only non-tautological content remains three permanent sorrys". §7: "each literal Lean statement is a deliberately weak, non-vacuous sha  
  ↳ fix: §7 caveat: add one sentence — "In fact each literal Prop is provable with a degenerate witness (named in the module docstrings: e.g. understands := (·  
  ↳ verifier: Keep the SS7 caveat sentence as proposed. DROP the abstract rewrite 'only non-tautological content' -> 'only non-theorem content': the replacement is worse (they ARE theorems, with sorry bodies) and '

### compression-intelligence__literature — 14 findings (1 critical, 2 major, 5 minor, 6 enhancement) · verified

- **compression-intelligence-L-002** [critical, conf 96, L2] `Papers/compression-intelligence/index.html:424 (§8 'Modern footing', BCL paragraph); same ` · **confirmed** / novel / fix_needs_change  
  '... and supports authorship attribution, with "no pre-baked knowledge of linguistics" [Benedetto et al. 2002].' — a quoted phrase attributed to Bened  
  ↳ fix: Re-attribute: 'with, as the video puts it, "no pre-baked knowledge of linguistics" [3Blue1Brown 2026b, 00:20]' — or quote BCL's own words: 'It does no
- **compression-intelligence-L-001** [major, conf 97, L1] `Papers/compression-intelligence/refs.bib:151 (@article{faddeev1956} url field)` · **confirmed** / novel / fix_ok  
  url = {https://www.mathnet.ru/eng/rm7903} given as the locator for Faddeev, D. K. (1956), 'On the Concept of Entropy of a Finite Probabilistic Scheme'  
  ↳ fix: Replace the url with the correct Math-Net.Ru record, verified 2026-09-03: https://www.mathnet.ru/eng/rm7756 (canonical: https://www.mathnet.ru/php/arc
- **compression-intelligence-L-005** [major, conf 90, L2] `Papers/compression-intelligence/index.html:271-275 (§5 'Only logarithms'), :438 (§10 'the ` · **partially** / novel / fix_needs_change  
  'The sequel's mathematical centerpiece is an argument most treatments skip ... what makes logs special among all the functions with this shape? ... Se  
  ↳ fix: In §5 replace 'an argument most treatments skip' with a sentence placing the result: 'This is the classical uniqueness of the logarithmic score as the  
  ↳ verifier: severity: minor (was major). §5 fix: narrow the scope rather than concede novelty — 'an argument most machine-learning treatments skip' — and add one placing sentence: 'In the statistics literature th

### proof-indigestion__core — 17 findings (4 major, 10 minor, 3 enhancement) · verified

- **proof-indigestion-C-001** [major, conf 92, L3] `Papers/proof-indigestion/index.html §11.1 (line ~497 'proves the 1961 lower bound χ(ℝ²) ≥ ` · **confirmed** / already_handled / fix_needs_change  
  "PhysProof/Combinatorics/MoserSpindle.lean proves the 1961 lower bound χ(ℝ²) ≥ 4 in two halves" and the theorem is named `chromatic_number_of_plane_ge  
  ↳ fix: Add the ~10-line theorem that actually states the bound, e.g. `theorem no_3_colouring_of_plane : ∀ c : ℝ × ℝ → Fin 3, ∃ p q : ℝ × ℝ, sqDist p q = 1 ∧   
  ↳ verifier: Severity: the finder says major, the landed L-010 verdict says minor. I side with major and note the disagreement: this is the paper whose section 11.1 thesis is 'not that the number is right, but tha
- **proof-indigestion-C-003** [major, conf 93, L2] `Papers/proof-indigestion/README.md ('The falsifier is stated: one external referee report ` · **partially** / novel / fix_needs_change  
  "this project's rate of contributing definitive mathematics is exactly zero (`physproof_definitive_rate_eq_zero`). The falsifier is stated: one extern  
  ↳ fix: In README.md, Papers/README.md and the papers-index entry replace 'The falsifier is stated: one external referee report refutes it' with 'The falsifie  
  ↳ verifier: Location corrected to PhysProof/Validation/ProofEconomyTest.lean:180 (PLAIN gloss); severity major -> minor (a Plain-Language Gloss governed by docs/PLAIN-LANGUAGE-PROTOCOL.md, not a kernel or paper c
- **proof-indigestion-C-004** [major, conf 85, L3] `Papers/proof-indigestion/index.html §9 table row 'publication | 13 papers served publicly'` · **partially** / novel / fix_needs_change  
  "PhysProof's measured stage profile is 682 provenance-verified proofs, 13 published papers, 0 external referee reports".  
  ↳ fix: Pick one definition and use it everywhere: either relabel the Measurement/paper row 'papers served (13, incl. 3 predrafts)' or set the value to the le  
  ↳ verifier: Severity major -> minor (terminology, not arithmetic; the precise surfaces already say 'served'). Fix: change the bare 'published' to 'served' (or 'papers served publicly, three of them predrafts') at
- **proof-indigestion-C-012** [major, conf 88, L2] `Papers/proof-indigestion/index.html §11.1 second paragraph ('entries whose bounds have not` · **confirmed** / already_handled / fix_needs_change  
  "That database is candid about its own weak point: entries whose bounds have not been independently checked carry an asterisk and 'require independent  
  ↳ fix: Replace the quotation with the README's actual words ('readers … should not blindly use the results on this site for any research-level publication, w  
  ↳ verifier: REFUTED sub-claim: 'the paper's motivating link between the asterisk and its chosen entry is weaker than stated'. The paper never claims C27a is asterisked - index.html:521 says the database is candid

### proof-indigestion__literature — 17 findings (2 major, 9 minor, 6 enhancement) · verified

- **proof-indigestion-L-001** [major, conf 95, L2] `Papers/proof-indigestion/index.html §11.1 (line ~213 of extracted text: 'That database is ` · **confirmed** / novel / fix_ok  
  entries whose bounds have not been independently checked carry an asterisk and "require independent validation before research use." (presented as a v  
  ↳ fix: Replace the quotation with the README's actual wording, e.g.: the database marks bounds 'for which the level of available verification is currently at  
  ↳ verifier: Severity major stands. Autonomy: L2 for the paper body (non-gated paper) and L1 for the Lean NARRATIVE comment (comment, not statement). Surfaces the fix must touch: index.html:521, main.tex:492, Mose
- **proof-indigestion-L-009** [major, conf 95, L3] `Papers/proof-indigestion/index.html §11.1 line 525 ('recorded_bounds_are_not_tight states ` · **confirmed** / novel / fix_ok  
  recorded_bounds_are_not_tight states the gap as a theorem … states in the kernel that this is NOT the record (5, de Grey 2018)  
  ↳ fix: Either (a) reword the paper/README to say the file RECORDS the gap in a docstring and a trivially-true arithmetic marker, or (b) give the theorem real  
  ↳ verifier: Major stands (a kernel claim described as carrying content it does not carry, in the honesty paper). Fix (a) — reword all five prose sites to 'a docstring-carried gap plus a trivially true arithmetic 

### language-of-thought__core — 13 findings (2 major, 9 minor, 2 enhancement) · verified

- **language-of-thought-C-001** [major, conf 97, L2] `Papers/language-of-thought/index.html disclaimer block ('What this is'), ~line 101; bundle` · **confirmed** / novel / fix_ok  
  "This paper asks what that result does to a formal predicate defined three years earlier for an entirely different purpose."  
  ↳ fix: Replace 'three years earlier' with 'three months earlier' in index.html, then re-run scripts/bundle-language-of-thought-paper.js.  
  ↳ verifier: Fix as proposed ('three months earlier'; 'a few months earlier' or 'eleven weeks earlier' is exact). Surfaces: Papers/language-of-thought/index.html line 105, then rebundle via scripts/bundle-language
- **language-of-thought-C-002** [major, conf 95, L2] `Papers/language-of-thought/index.html §1, paragraph beginning 'Something specific. In June` · **confirmed** / novel / fix_ok  
  "In June 2026 we published a companion module compiling an interpretability paper on global workspaces"  
  ↳ fix: Change 'In June 2026' to 'In July 2026' (or 'A week after Kean et al. appeared, in session 713'). main.tex line 113 avoids the date and needs no chang  
  ↳ verifier: Change line 146 to 'In July 2026' (or 'A week after Kean et al. appeared, in session 713'); rebundle. main.tex line 113 has no date. L2.

### language-of-thought__literature — 13 findings (9 minor, 4 enhancement) · verified


### common-model__core — 22 findings (1 critical, 7 major, 11 minor, 3 enhancement) · verified

- **common-model-C-001** [critical, conf 97, L3] `PhysProof/Validation/CognitiveArchitectureTest.lean:617-618 (brain_far_below_landauer_ceil` · **refuted** / novel / fix_wrong  
  HTML §9: 'The whole cortex — 86.1 billion neurons at ten spikes per second each — produces about 8.6×10^11 state changes per second. Nine to ten order  
  ↳ fix: Restate as `(10:ℝ)^9 * ((861:ℝ)/10 * 10^9 * 10) < 67/10 * 10^21` (or as an explicit ratio bound `67/10*10^21 / (861/10*10^9*10) > 10^9`), keep a docst  
  ↳ verifier: NO DEFECT. Withdraw. At most an optional L1 legibility edit: re-parenthesise the numerals so the 10^9 headroom factor is visually separated from the spike-rate product, with no claim of a prior error.
- **common-model-C-002** [major, conf 95, L3] `Papers/common-model/index.html abstract line 108 ('we state the four idealisations this re` · **confirmed** / novel / fix_needs_change  
  Abstract: 'retrieval time is F(f−1), linear in fan ... we state the four idealisations this rests on as hypotheses of the theorem.'  
  ↳ fix: Either (a) restate the theorem over the model: `(hq : Orthonormal ℝ q) (k : Fin f) (hf : 1 < f) : retrievalTime F (activationOfCosine (cueCosine (memo  
  ↳ verifier: Same finding, severity minor-to-major (a claim about the FORM of a kernel statement, not about its truth -- the theorem is true and the three idealisations really are carried by the input). Surfaces t
- **common-model-C-003** [major, conf 90, L3] `Papers/common-model/index.html §5 lines 252-254 ('So a role-sensitive vector-symbolic enco` · **confirmed** / novel / fix_needs_change  
  'We prove Arora et al.'s parenthetical qualifier "(non-commutative circular convolution)" is necessary ... So a role-sensitive vector-symbolic encodin  
  ↳ fix: Qualify everywhere: 'necessary for the triple-product encoding x⊛r⊛y that Arora et al. use'; drop or rewrite 'a role-sensitive vector-symbolic encodin  
  ↳ verifier: Same finding. Surfaces: Papers/common-model/index.html:255 (the finder's 252-254 is off by one to three); Papers/common-model/main.tex:533-534 (same sentence, NOT flagged by the finder); PhysProof/Fou
- **common-model-C-004** [major, conf 92, L3] `PhysProof/Foundations/Cognition/AwarenessBridge.lean:452-466 (SemanticConvergence, ProofTh` · **confirmed** / novel / fix_needs_change  
  Lean docstrings: SemanticConvergence is 'Stated over a shared structure type'; ProofTheoreticConvergence is 'each formula entails the next'. Paper: th  
  ↳ fix: Fix the definitions to match the docstrings: ProofTheoretic — add a translation relation between languages (or state Proves across a shared Formula ty  
  ↳ verifier: Same finding, with the fix reordered. MINIMAL correct fix (L1/L2, no risk): correct the two docstrings -- ProofTheoreticConvergence is reflexivity, not cross-entailment; and disambiguate SemanticConve
- **common-model-C-005** [major, conf 90, L3] `Papers/common-model/index.html §9 theorem box line 363-364 ('its bit content is a real num` · **confirmed** / novel / fix_ok  
  'A compact state space at any strictly positive precision ε admits a finite ε-net, so the number of ε-distinguishable states is finite and its bit con  
  ↳ fix: Replace precisionBits_finite with a genuine statement, e.g. `∃ (net : Finset X), ↑net ⊆ S ∧ S ⊆ ⋃ x ∈ net, ball x ε ∧ precisionBits net = Real.logb 2   
  ↳ verifier: Same finding, scope narrowed: the vacuous `precisionBits_finite` is the defect (major, L3); the paper's citation list is clean and only the prose over-reaches (L2). The fix should PREFER pointing at t
- **common-model-C-006** [major, conf 80, L2] `Papers/common-model/index.html abstract line 108 ('about 4.25 unassigned decades of 17.5')` · **confirmed** / novel / fix_needs_change  
  'as points the bands leave about 4.25 unassigned decades of 17.5'  
  ↳ fix: Correct to '~4.25 unassigned decades of the ~11.5-decade span from 100 µs to a year' (or state the endpoints that give 17.5), add the fourth exhibited  
  ↳ verifier: Same finding, confidence raised to ~95 and severity raised to major (a wrong number in the abstract of a published paper). Corrected number: ~11.5 decades, 100 microseconds to a year. Surfaces: Papers
- **common-model-C-013** [major, conf 65, L3] `Papers/common-model/index.html §9 line 354 ('Energy: nothing. A bound derived from physics` · **partially** / novel / fix_ok  
  'A2 — thermodynamic grounding arrives zero times. Not weakly, not in passing. Across eleven papers ... Energy: nothing. A bound derived from physics:   
  ↳ fix: Replace the absolutes with the precise claim: 'no paper prices cognition against an energy/entropy budget (Landauer or Bekenstein); the one appearance  
  ↳ verifier: Severity DOWN from major to minor, confidence ~70. The defect is confined to one absolute clause -- 'A bound derived from physics: nothing' (index.html:354) -- which the paper's own section 6.3 contra
- **common-model-C-021** [major, conf 85, L2] `Papers/common-model/index.html §3 'The 20 Hz ceiling' line 226 ('Three assumptions sit nex` · **confirmed** / novel / fix_needs_change  
  'Three assumptions sit next to each other in Table 1 without being multiplied together.' / 'This is the consequence the 2017 consensus states the ingr  
  ↳ fix: Reword: 'The consensus statement notes the serial bottleneck in a sentence; it does not quantify it. The three theorems make the ceiling exact: 20 Hz,  
  ↳ verifier: Same finding, but RELOCATED and with a corrected line number. The over-claim is in the LEAN, at PhysProof/Foundations/Cognition/CognitiveCycle.lean:58 and :460-462. The paper sentence the finder cites

### common-model__literature — 28 findings (7 major, 16 minor, 5 enhancement) · verified

- **common-model-L-001** [major, conf 98, L1] `Papers/common-model/refs.bib @article{jackson2020} author field; Papers/common-model/main.` · **confirmed** / novel / fix_needs_change  
  author = {Jackson, Charles L.} / 'C.~L.~Jackson, Thoughts on bands of action, CMCB 1(3) 710-716'  
  ↳ fix: refs.bib: author = {Jackson, Philip C.}; main.tex: P.~C.~Jackson. Note Jackson is also the 4th author of kralik2020, so the two entries should agree.  
  ↳ verifier: Papers/common-model/refs.bib:204 (author = {Jackson, Charles L.}), Papers/common-model/main.tex:1170 (\bibitem{jackson} C.~L.~Jackson) AND Papers/common-model/main.tex:584 ('Charles Jackson's complain
- **common-model-L-002** [major, conf 98, L1] `Papers/common-model/refs.bib @inproceedings{westyoung2017} author field; main.tex \bibitem` · **confirmed** / novel / fix_ok  
  author = {West, Robert L. and Young, Rebekah}  
  ↳ fix: refs.bib: Young, Jeremy T.; main.tex: J.~T.~Young.  
  ↳ verifier: None
- **common-model-L-007** [major, conf 97, L2] `index.html abstract ('admit — citing two personal communications — that the test needs inf` · **confirmed** / novel / fix_needs_change  
  Redd & Younger's two supporting citations (Kaplan 1995, Costa 2017) are both personal communications  
  ↳ fix: Abstract: 'citing a textbook caveat and one personal communication'. §8: 'One supporting citation is a textbook (Kaplan & Glass 1995); the other is a   
  ↳ verifier: 'Both citations are personal communications' is false at SIX sites, not four: Papers/common-model/index.html:108 (abstract, 'admit -- citing two personal communications'), index.html:331, Papers/commo
- **common-model-L-012** [major, conf 90, L2] `index.html abstract ('as points the bands leave about 4.25 unassigned decades of 17.5') an` · **partially** / novel / fix_wrong  
  Newell's verbal band table leaves about 4.25 unassigned decades of a ~17.5-decade span  
  ↳ fix: Either prove the decade count (state the four gaps and the span as a theorem over log10 bounds) and print the proved numbers, or delete the two unprov  
  ↳ verifier: Papers/common-model/index.html:108 (abstract) and :263, Papers/common-model/main.tex:568, PhysProof/Foundations/Cognition/CognitiveCycle.lean:389-393, and dashboard/src/assets/common-model-paper.js pr
- **common-model-L-016** [major, conf 95, L2] `index.html §1 ('in Robert West's words in the Bulletin's introduction — it "led to the sta` · **partially** / novel / fix_needs_change  
  The 'startling finding that the wide range of researchers in the room … agreed' passage is Robert West's own editorial prose  
  ↳ fix: 'in the 2017 symposium description by Laird, Lebiere and Rosenbloom, reprinted in West's introduction to Volume 1(2)'. Same fix in main.tex, refs.bib   
  ↳ verifier: Only Papers/common-model/index.html:136 and dashboard/src/assets/common-model-paper.js attribute the 'startling finding' passage to Robert West. Fix there: 'in the 2017 symposium description by Laird,
- **common-model-L-018** [major, conf 95, L2] `index.html §3 ('Steine-Hanson, Koh and Stocco tested the Common Model against two alternat` · **confirmed** / novel / fix_needs_change  
  The HCP test of the Common Model is the 2018 Procedia pilot (206 participants, two tasks, two alternatives)  
  ↳ fix: Cite Stocco et al. 2021 in §3 and §11; add its seven-task result as Measurements in Validation/CognitiveArchitectureTest.lean (200 participants, seven  
  ↳ verifier: Same finding; two corrections to the fix. (1) AUTONOMY SPLIT: citing Stocco et al. 2021 in §3/§11, refs.bib and Appendix B is L2; the Lean half is L3 -- new Measurements in PhysProof/Validation/Cognit
- **common-model-L-020** [major, conf 95, L2] `index.html abstract ('twenty-three numbered architectural assumptions') and §1 ('a table o` · **refuted** / novel / fix_wrong  
  Laird, Lebiere & Rosenbloom's Table 1 lists twenty-three numbered assumptions  
  ↳ fix: 'sixteen numbered assumptions in four groups (with lettered sub-points)' everywhere; or state the counting rule explicitly if a different one was inte  
  ↳ verifier: No defect. 'Twenty-three numbered architectural assumptions' is correct and is Laird et al.'s own count (Table 2's 23 assessment columns). Leave Papers/common-model/index.html:108, :138, :142, :177; m

### aware-sun__core — 26 findings (3 major, 20 minor, 3 enhancement) · verified

- **aware-sun-C-001** [major, conf 92, L2] `Papers/aware-sun/index.html §8.1 line 352 ('The typed power-vs-energy budgets that make th` · **confirmed** / novel / fix_ok  
  typed PowerBudget/EnergyBudget in SolarComputeSubstrate.lean making the old bare comparison unstateable  
  ↳ fix: Reword both sentences: 'the typed budgets force the M☉c²/L☉ horizon into the open wherever a stock is compared to a flow; the bare ℚ rate comparison r  
  ↳ verifier: Unchanged in substance and severity (major -- a false claim inside a published ERRATUM, the one place the project's honesty discipline is most load-bearing). Four surfaces carry it and all four must m
- **aware-sun-C-002** [major, conf 95, L2] `Papers/aware-sun/figures/fig9-atom-budget-ladder.svg ('Whole Earth (quantum) 1.3×10⁷² ops/` · **confirmed** / novel / fix_needs_change  
  V4.1: 'nine "quantum" labels survived for the cost model V4.0 relabelled ab-initio DFT; all corrected.'  
  ↳ fix: Relabel the five strings to 'ab-initio' / 'ab-initio DFT 10⁷/atom·step' in figs 9, 11, 12, 16; rebundle (node scripts/bundle-aware-sun-paper.js); add   
  ↳ verifier: Confirmed, severity major, with three corrections to the fix. (1) The count is 5 FIDELITY labels across 4 figures (fig9 x2, fig11 x1, fig12 x1, fig16 x1); fig12 also contains 'floor: quantum measureme
- **aware-sun-C-003** [major, conf 95, L1] `Papers/aware-sun/README.md (whole file; last commit 33270f785 2026-06-17)` · **confirmed** / novel / fix_needs_change  
  Status: V3.2 · 2026-06-17 · LIVE … Figures (17 hand-authored SVGs) … computronium (< asteroid belt) … N×10²² (quantum) … Publishing (deferred — local   
  ↳ fix: Rewrite README.md to V4.1: 18 figures, five permanent sorrys, V4.0 erratum summary (stock/flow × reversibility), belt claim withdrawn, ab-initio relab  
  ↳ verifier: Confirmed, severity major, but AUTONOMY IS WRONG: this is not L1. Rewriting the README restates the permanent-sorry count, the withdrawn asteroid-belt claim and the retired 'quantum' fidelity -- conte

### aware-sun__literature — 14 findings (4 major, 5 minor, 5 enhancement) · verified

- **aware-sun-L-001** [major, conf 97, L1] `Papers/aware-sun/index.html §7 'The hardware' paragraph (line 295, cite '[Bradbury 1997; S` · **confirmed** / novel / fix_ok  
  Inline citations still read 'Huston & Wright 2023' while the V4.1 changelog states: '"Huston & Wright 2023" credited a co-author who is not on the pap  
  ↳ fix: Replace 'Huston & Wright 2023' with 'Wright 2023' in both inline citations (§7 hardware, §Literature); update refs.bib huston2023 → author={Wright, Ja  
  ↳ verifier: Same defect; correct the evidence line numbers to index.html:295, :422 (inline cites), :526 (corrected entry), :506 (the changelog sentence asserting the fix), refs.bib:89, and note 3 occurrences in t
- **aware-sun-L-002** [major, conf 92, L2] `Papers/aware-sun/index.html line 295 (§7 'The hardware') and line 422 (§Literature: 'Bradb` · **confirmed** / novel / fix_needs_change  
  'Phases 1–2 are the canonical megastructure: a Dyson swarm grown into a Matrioshka brain [Bradbury 1997; Sandberg 1999; Huston & Wright 2023] — nested  
  ↳ fix: Rewrite the §7 sentence to state Wright's actual result: 'Wright [2023] shows that at the Landauer/Landsberg limit nesting adds no computational rate   
  ↳ verifier: Keep as major, narrowed to index.html:295 as the defect and :422 as an imprecision. Rewrite must not overstate in the other direction: Wright's result is 'little to no advantage', specifically for com
- **aware-sun-L-004** [major, conf 90, L2] `Papers/aware-sun/index.html §3 'Landauer compute ceiling' (line ~226), §8.1 (line ~372), A` · **confirmed** / novel / fix_ok  
  'against a cold 2.725 K sink, ∼1.5×10⁴⁹' and §7: 'the outer cold shells approaching the cold-sink ceiling of §3'.  
  ↳ fix: Add one sentence to §3 (and a footnote to §7 'approaching the cold-sink ceiling'): 'The 2.7 K figure is an idealized upper bracket, not an operating p  
  ↳ verifier: Confirmed at major, with the evidence corrected to 'one occurrence of "radiator" in the paper, at :507 in the V4.0 changelog, describing the Lean caveat rather than stating it'. Fix as proposed — the 
- **aware-sun-L-008** [major, conf 90, L3] `Papers/aware-sun/index.html §7 'The buildout' (extracted line 85: 'Phase 2 (Matrioshka bra` · **confirmed** / novel / fix_needs_change  
  Phase 2 — a full Dyson swarm/Matrioshka brain built from ~one Mercury mass (3.3×10²³ kg) — delivers ~10⁴⁹ ops/s, i.e. the cold-sink (2.7 K) Landauer c  
  ↳ fix: (1) Restate Phase 2 as '~10⁴⁷ ops/s at 1 AU (T≈390 K); ~3×10⁴⁷ if a Mercury mass of 0.01 kg/m² film is flown out to ~11 AU (T≈120 K); the 2.7 K ceilin  
  ↳ verifier: Confirmed at major, but NARROW it or it over-corrects. §7.1's 'buys the radiated-power budget of ~10^45-10^49 ops/s' (index.html:322) is a stated SINK-POLICY range (photosphere sink to CMB sink), and 

### objectivity-geometry__core — 11 findings (9 minor, 2 enhancement) · verified


### objectivity-geometry__literature — 15 findings (2 major, 6 minor, 7 enhancement) · verified

- **objectivity-geometry-L-001** [major, conf 97, L2] `Papers/objectivity-geometry/index.html §6 non-claim 5 ('Zwolak & Zurek\'s environment-stru` · **confirmed** / novel / fix_ok  
  NJP 14, 083010 (2012) 'The rise and fall of redundancy' is attributed to Zwolak & Zurek.  
  ↳ fix: HTML §6: 'Riedel, Zurek & Zwolak, "The rise and fall of redundancy in decoherence and quantum Darwinism," NJP 14, 083010 (2012) and Zwolak & Zurek, "R  
  ↳ verifier: Confirmed as filed; severity major and autonomy L2 both stand (C-004's verdict reconciles its own 'minor/L1' up to this grading). Two refinements to the fix. (1) The replacement must keep the sentence
- **objectivity-geometry-L-004** [major, conf 95, L2] `Papers/objectivity-geometry/index.html §8 ('superconducting circuits (Touil et al. 2025, b` · **confirmed** / novel / fix_needs_change  
  Science Advances 11, eadx6857 (2025) is a paper by 'Touil et al.'  
  ↳ fix: Cite as 'Zhu et al. 2025' (Zhu, Salice, Touil, …, Mondaini), Science Advances 11, eadx6857, doi:10.1126/sciadv.adx6857, arXiv:2504.00781, with the ful  
  ↳ verifier: Fix text correct and non-weakening; four additions. (1) MISSING SURFACE: dashboard/src/html/darwinism.js:394 prints 'Touil et al. 2025 (superconducting)' with the same DOI in the live simulator's meas

### einselection-coarse-grained__core — 17 findings (1 critical, 1 major, 13 minor, 2 enhancement) · verified

- **einselection-coarse-grained-C-016** [critical, conf 90, L3] `Papers/einselection-coarse-grained/index.html §5.1 (lines ~404-412), §8 table row 3 (lines` · **confirmed** / partially / fix_ok  
  "Daniels, Krakauer & Flack (2012) measured ... that sparse subsets of one to three individuals reconstruct the collective-conflict macro-variable: 72   
  ↳ fix: Paper: rewrite §5.1/§8/§9(4)/plain-terms box to state what was measured — 'the sparse conflict code's basis groups are 72 ± 8% socially meaningful (ki  
  ↳ verifier: Confirmed in full, at higher confidence than filed (95, primary source re-quoted twice). The fix is correct as written and, importantly, honest in the right direction: it preserves the numeric fields 
- **einselection-coarse-grained-C-017** [major, conf 90, L3] `Papers/einselection-coarse-grained/index.html §5.1 (lines ~408-411: 'model KL divergences ` · **confirmed** / partially / fix_ok  
  KL 0.04 (sparse) vs 0.21 bits ('dense shuffled null') — presented alongside the 72/30 figures as the same sparse-vs-null comparison  
  ↳ fix: §5.1: 'the sparse model fits the fight-size distribution at 0.04 bits KL against 0.21 bits for the pairwise maximum-entropy (spin-glass) model'; same   
  ↳ verifier: Confirmed as stated; severity major is right. The fix is correct and preserves the theorem. Three additions. (1) The rename `dkfDenseKL` -> `dkfSpinGlassKL` also requires updating `dkf_sparse_kl_ratio

### einselection-coarse-grained__literature — 11 findings (3 major, 4 minor, 4 enhancement) · verified

- **einselection-coarse-grained-L-001** [major, conf 97, L2] `Papers/einselection-coarse-grained/refs.bib @article{Touil2025}; index.html §8 table row '` · **confirmed** / partially / fix_needs_change  
  refs.bib: author = {Touil, Akram and others}, title = {Observation of quantum Darwinism with superconducting circuits}, journal = Science Advances, ye  
  ↳ fix: refs.bib: author = {Zhu, Zitian and Salice, Kiera and Touil, Akram and Bao, Zehang and Song, Zixuan and Zhang, Pengfei and Li, Hekang and Wang, Zhen a  
  ↳ verifier: Papers/einselection-coarse-grained/refs.bib @article{Touil2025} and index.html:596 (SS8 table) + :665 (SS10 ref 12) attribute doi:10.1126/sciadv.adx6857 to 'Touil, Akram and others' / 'A. Touil et al.
- **einselection-coarse-grained-L-004** [major, conf 88, L3] `Papers/einselection-coarse-grained/index.html §5.1 ('72 ± 8% predictive accuracy against 3` · **confirmed** / partially / fix_needs_change  
  Paper: Daniels, Krakauer & Flack (2012) measured 'that sparse subsets of one to three individuals reconstruct the collective-conflict macro-variable:   
  ↳ fix: Relabel, do not renumber: the ℚ values 72/100 ± 8/100 and 30/100 ± 13/100 are correct as numbers, and the interval-separation falsifier 0.64 > 0.43 st  
  ↳ verifier: CRITICAL (raised from major). Papers/einselection-coarse-grained/index.html:405-410 (SS5.1), :598-602 (SS8 table 'sparse-code vs null accuracy'), SS9 item 4, the plain-terms box after SS5.2; README.md
- **einselection-coarse-grained-L-005** [major, conf 95, L2] `Papers/einselection-coarse-grained/index.html §1 bullets 'einselection' ('Zurek 2003, Eqs.` · **confirmed** / partially / fix_ok  
  'Decoherence kills superpositions of pointer states and preserves the pointer states themselves (Zurek 2003, Eqs. 3.3–3.5)' and 'the predictability si  
  ↳ fix: Paper §1: 'Zurek 2003, §IV.A, Eqs. 4.2–4.5' for the einselection model and 'Zurek 2003, §IV.D (and §V.C in phase space)' for the predictability sieve.  
  ↳ verifier: Papers/einselection-coarse-grained/index.html SS1 attributes 'decoherence kills superpositions of pointer states and preserves the pointer states themselves' to 'Zurek 2003, Eqs. 3.3-3.5' and the pred

### quantum-cyclic-universe__core — 15 findings (3 major, 9 minor, 3 enhancement) · verified

- **quantum-cyclic-universe-C-02** [major, conf 92, L3] `Papers/quantum-cyclic-universe/index.html line 195 (Capstone theorem box) + PhysProof/Phys` · **confirmed** / novel / fix_needs_change  
  Paper: 'from the single premise of a commensurable spectrum, the model is (i) exactly periodic, (ii) ..., (iii) with a positive finite period, and (iv  
  ↳ fix: Paper: reword (iv) as 'the admissible window [10^10, e^{10^66}] is non-empty — a fact about constants, independent of the spectrum'; drop 'Every conju  
  ↳ verifier: Locations corrected: Papers/quantum-cyclic-universe/index.html:203-204 (Capstone box); PhysProof/Physics/Cosmology/CyclicUniverse/BoltzmannBrainBound.lean:69-71 (module docstring, the 'lying in' phras
- **quantum-cyclic-universe-C-03** [major, conf 90, L2] `Papers/quantum-cyclic-universe/index.html line 240 (§4 theorem box 'The cosmological const` · **confirmed** / partially / fix_ok  
  'the Hilbert dimension D = e^{3π/(GΛ)} is a determined function of (G, Λ), not a free parameter.' cited to `dimension_determined_by_Lambda` inside a g  
  ↳ fix: In the §4 box, state that `dimension_determined_by_Lambda` is a definitional restatement (rfl) and that the kernel content of the de Sitter module is   
  ↳ verifier: As filed, with severity minor (not major) and paper location index.html:252 / lead :250. Fix is correct and does not weaken anything. Add to the fix: rebundle dashboard/src/assets/cyclic-universe-pape
- **quantum-cyclic-universe-C-01** [major, conf 95, L3] `Papers/quantum-cyclic-universe/index.html line 249 (§4 theorem box 'The Past Hypothesis is` · **confirmed** / partially / fix_needs_change  
  'S_QB ≥ 0 for every admissible state, with equality for a state concentrated in a one-dimensional macrostate.' and §2: 'Coarse-graining partitions Hil  
  ↳ fix: Paper (L2): in the §4 box write 'S_QB ≥ 0 whenever every Born weight p_a is nonnegative (which holds for genuine orthogonal projectors; the Lean struc  
  ↳ verifier: Same defect, corrected locations and a changed Lean remedy. LOCATIONS: Papers/quantum-cyclic-universe/index.html:259 (Sec.4 box 'The Past Hypothesis is the entropy minimum') and :178 ('orthogonal proj

### quantum-cyclic-universe__literature — 9 findings (2 major, 6 minor, 1 enhancement) · verified

- **quantum-cyclic-universe-L-01** [major, conf 90, L2 ] `Papers/quantum-cyclic-universe/index.html line 162 (§2 'The fundamental period is $T_* = 2` · **confirmed** / novel / fix_needs_change  
  "the spectrum is commensurable when there is a scale ω>0 with every E_k an integer multiple of ω. The fundamental period is T_* = 2π/ω."  
  ↳ fix: Paper §2: 'T_* = 2π/ω is a period of the evolution (the fundamental period when the integers p_k over populated modes are coprime, as CDD assume in eq  
  ↳ verifier: Same defect, but the fix is incomplete on three axes. (a) SITE LIST: repo-wide `grep -rn 'fundamental period' --include='*.lean' --include='*.html' --include='*.js'` (excluding .lake and META/audit) r
- **quantum-cyclic-universe-L-02** [major, conf 80, L2] `Papers/quantum-cyclic-universe/index.html Abstract ('Their central observation: if the ene` · **confirmed** / novel / fix_needs_change  
  "Their central observation: if the energy-eigenvalue differences are commensurable ... the evolution becomes exactly periodic with period T_* = 2π/ω"  
  ↳ fix: Add reference: S. M. Carroll, Completely Discretized, Finite Quantum Mechanics, Found. Phys. 53, 90 (2023), doi:10.1007/s10701-023-00726-6, arXiv:2307  
  ↳ verifier: Confirmed, but SEVERITY SHOULD DROP major → minor, and the fix needs one more surface. On severity: the uncredited 'earlier paper' is by Sean M. Carroll, the C of CDD, so 'Their central observation' a

### validation-as-proof__core — 23 findings (6 major, 14 minor, 3 enhancement) · verified

- **validation-as-proof-C-001** [major, conf 95, L2] `Papers/validation-as-proof/index.html (served; footer says 'rendered from validation-as-pr` · **confirmed** / novel / fix_needs_change  
  Served HTML is the render of the md. The s738 audit report (META/papers-accuracy-audit-2026-07-26.md §3/§7) records that corrections were published vi  
  ↳ fix: Re-render index.html from the md (the Corrections section and the 224->227 fix), then re-run node scripts/bundle-validation-as-proof-paper.js; add the  
  ↳ verifier: FIX MUST CHANGE: 'Re-render index.html from the md' would REGRESS the page. My scratch re-render drops four hand edits present only in index.html: (1) <meta property=og:url>, <meta property=og:site_na
- **validation-as-proof-C-002** [major, conf 98, L2] `Papers/validation-as-proof/index.html Conclusion, paragraph beginning 'Running alongside t` · **confirmed** / partially / fix_needs_change  
  'Eight node-bounds have been converted so far — the BCS gap ratio, the Josephson flux quantum, the three quantum-speed-limit coefficients, the de Sitt  
  ↳ fix: Change the Conclusion sentence to 'Sixty node-bounds (68 at the September 2026 recount) ... the first eight being the BCS gap ratio, ...' so the enume  
  ↳ verifier: Same fix, with 68 -> 66: 'Sixty node-bounds (66 at the September 2026 recount) ... the first eight being the BCS gap ratio, ...'. Surfaces the fix must also touch: Papers/validation-as-proof/index.htm
- **validation-as-proof-C-003** [major, conf 90, L2] `Papers/validation-as-proof/index.html §2.B final paragraph ('A reasonable estimate is that` · **confirmed** / partially / fix_needs_change  
  '~15–20% of PhysProof's TestablePrediction content is genuine AIAA-validation ... Compounded with the 42.9% coverage figure ... roughly 6–8%'  
  ↳ fix: Recompute the validation-subset fraction from the live chip count plus the named non-derived validation theorems (e.g., derived 68 + shift-detection +  
  ↳ verifier: Same finding, corrected inputs and level. Recompute uses 66 derived (chip regex, verified) over 282 experiments (README AUTO-STATE) times coverage_pct 40.0 -> the derived-only floor is ~9.4%; adding t
- **validation-as-proof-C-006** [major, conf 92, L2] `Papers/validation-as-proof/index.html §3.B 'Three structural defenses exist for this surfa` · **confirmed** / novel / fix_ok  
  'Four mutation classes (value shift on Z mass; digit-transposition on α^{-1}; unit-confusion on proton mass ...; sign-flip on electron mass) each gene  
  ↳ fix: Amend §3.B: 'the α^{-1} digit-transposition mutant is rejected only against the CODATA 1σ band and PASSES the canonical [137.03, 137.04] bound (alpha_  
  ↳ verifier: Fix is correct. One category correction: the SS3.B sentence is LITERALLY TRUE as written (each of the four classes does generate a named neg-consistentWith theorem), so the category is 'under-disclosu
- **validation-as-proof-C-007** [major, conf 93, L2] `Papers/validation-as-proof/index.html §2.C last paragraph ('the consistency proof against ` · **confirmed** / novel / fix_needs_change  
  Consistency proofs check central-value containment; measurement uncertainty is not propagated.  
  ↳ fix: Rewrite: 'the consistency proof checks that the whole 1σ interval [0.95, 1.03] lies inside the generous bound [0, 2]; what is not propagated is uncert  
  ↳ verifier: Fix must also correct the BOUND, not just the semantics. Rewrite SS2.C as: 'the consistency proof checks that the whole 1sigma interval [0.95, 1.03] lies inside the bound [0.93, 2] (LandauerTest.lean:
- **validation-as-proof-C-008** [major, conf 88, L2] `Papers/validation-as-proof/index.html §5.D ('The literature is decisive. Bell's theorem ..` · **confirmed** / novel / fix_ok  
  Bell's theorem rules out literal digital physics; the Wikipedia article (retrieved May 17, 2026) says digital-physics models 'have so far been disqual  
  ↳ fix: Narrow to 'Bell's theorem plus the loophole-free experiments rule out local-hidden-variable digital physics (classical deterministic cellular automata  
  ↳ verifier: Fix is correct. It must ALSO touch Tension 7's Resolution (md:404), which repeats the same overclaim verbatim ('Bell's theorem and Lorentz/symmetry considerations rule out literal digital physics'), p

### validation-as-proof__literature — 32 findings (13 major, 16 minor, 3 enhancement) · verified

- **validation-as-proof-L-001** [major, conf 98, L2] `Papers/validation-as-proof/validation-as-proof.md:422 (Conclusion); index.html line ~360 (` · **confirmed** / partially / fix_needs_change  
  "Eight node-bounds have been converted so far — the BCS gap ratio, the Josephson flux quantum, the three quantum-speed-limit coefficients, the de Sitt  
  ↳ fix: Replace 'Eight node-bounds have been converted so far — <seven names>' with 'Sixty-six node-bounds (as of 2026-09) have been converted so far, includi  
  ↳ verifier: Papers/validation-as-proof/validation-as-proof.md:422 (+ index.html:~360 and dashboard/src/assets/validation-as-proof-paper.js, 1 hit each) still reads 'Eight node-bounds have been converted so far', 
- **validation-as-proof-L-002** [major, conf 95, L2] `Papers/validation-as-proof/validation-as-proof.md:131 (§2.E recon paragraph); index.html:2` · **confirmed** / partially / fix_ok  
  "the optimal-cloning `5/6` ceiling (still an asserted literal — only the structural `no_cloning` falsifier ruling out `F = 1` is derived); and the Hol  
  ↳ fix: Rewrite the recon paragraph in past tense ('At the June 2026 snapshot the recon excluded …; three of those — Rydberg, optimal cloning 5/6, Tsirelson —  
  ↳ verifier: unchanged from the finding, with one addition: the Myrheim-Meyer, su(3) dim = 8 and Holevo exclusions named in the same sentence are still accurate (no *_matches_derived theorem carries those names), 
- **validation-as-proof-L-004** [major, conf 96, L2] `Papers/validation-as-proof/index.html (served) and dashboard/src/assets/validation-as-proo` · **confirmed** / novel / fix_ok  
  md §'Corrections (2026-07-26)' lists ten s738 corrections (Singh conflation, MMLU, Phi-4, Schaeffer satire, NSF FMitF, ARIA, NUREG, Sandia, Mathlib da  
  ↳ fix: Append the Corrections section to index.html (and rebuild the bundle) so the erratum is served, matching the practice in the other amended papers.  
  ↳ verifier: Papers/validation-as-proof/validation-as-proof.md:594-609 carries a ten-item 'Corrections (2026-07-26)' erratum that appears on NEITHER served surface (0 hits in index.html and in dashboard/src/assets
- **validation-as-proof-L-005** [major, conf 97, L2] `validation-as-proof.md:338 (§8): "verifying all of Mathlib at 20–50% the speed of the C++ ` · **confirmed** / novel / fix_ok  
  Lean4Lean verifies Mathlib "at 20–50% the speed of the C++ reference"  
  ↳ fix: "verifying all of Mathlib while running 20–50% slower than the C++ reference".  
  ↳ verifier: unchanged; add that the error runs against the cited work (it understates Lean4Lean's performance) and that all three surfaces carry exactly one occurrence.
- **validation-as-proof-L-012** [major, conf 90, L3] `validation-as-proof.md:57 (§1.E churn cost), :153 (§3.B), :239 (§5.C component (b)), :420 ` · **refuted** / novel / fix_wrong  
  "pre-registered evaluation gates against named future-PDG releases … remain unimplemented"; "measurements are external now"; all Measurements cite PDG  
  ↳ fix: Cite PDG 2026 (IJMPA 41, 2630011) in §1.E/§3.B/Conclusion; state that the third enhancement's first target has arrived; land the first gate: `PhysProo  
  ↳ verifier: Downgrade to an ENHANCEMENT with no paper defect: the Review of Particle Physics (2026) (IJMPA 41, 2630011) has now been published, so the third architectural enhancement's forward-gate target has arr
- **validation-as-proof-L-014** [major, conf 75, L2] `validation-as-proof.md:159 (§3.C Digital twins)` · **confirmed** / novel / fix_ok  
  Kemkar et al. (2024) is "the closest cross-domain analog where 'verifiable' is taken seriously as methodology"; "their multi-scale validation protocol  
  ↳ fix: "their tissue-level modeling protocol, which embeds cellular models and proposes validation against tumour imaging, is a cross-domain analog of valida  
  ↳ verifier: md:159 attributes to Kemkar et al. (2024) a 'multi-scale validation protocol (tissue-level, cell-level, molecular-level cross-checking)'. The article proposes two validation comparisons - tissue-level
- **validation-as-proof-L-016** [major, conf 85, L2] `validation-as-proof.md:478 (References, 'Douglas, F. (n.d.)') and :41 (§1.C)` · **confirmed** / novel / fix_ok  
  "Douglas, F. (n.d.). Formalization of free quantum field theory. Harvard Mathematics / Lean community in-progress tracking. https://leanprover-communi  
  ↳ fix: Either locate the real artifact (a Michael R. Douglas CMSA talk/preprint on formalizing QFT in Lean, with URL and date) and cite it with the correct n  
  ↳ verifier: unchanged, with the resolution supplied: the real artifact is Michael R. Douglas, 'Axioms for physical reasoning: codifying the Seiberg-Witten solution in Lean', arXiv:2607.06379 (7 July 2026) - see L
- **validation-as-proof-L-020** [major, conf 85, L2] `validation-as-proof.md:31 (§1.A seL4 paragraph)` · **confirmed** / novel / fix_ok  
  "~340 lines of ARM assembly, ~1,200 lines of boot code, and hardware behavior are all assumptions, with \"small defects… detected in every class of un  
  ↳ fix: Either locate the real source of the 340/1,200-line figures and the 'every class of unverified code' sentence (candidates: seL4 FAQ 'proof' page, Heis  
  ↳ verifier: unchanged; add that the SOSP 2009 text does support the paper's substantive point in its own words ('We assume correctness of compiler, assembly code, and hardware'), so the sentence can be repaired w
- **validation-as-proof-L-021** [major, conf 85, L2] `validation-as-proof.md:75 (§2.B, AIAA definitions in quotation marks) and :94 ("the AIAA d` · **confirmed** / novel / fix_ok  
  Verification = "determining if a computational simulation accurately represents the conceptual model"; validation = "determining if a computational si  
  ↳ fix: Quote the three AIAA definitions verbatim (with the glossary URL) and rewrite line 94 as: 'AIAA's calibration is defined by parameter adjustment; we a  
  ↳ verifier: unchanged, with two additions: (a) the AIAA Sec. 4.2 claim at md:75 could not be verified (G-077-1998 is paywalled) - only the three definitions are settled, via the NASA GRC NPARC glossary, which att
- **validation-as-proof-L-022** [major, conf 88, L1] `validation-as-proof.md:528 (References, Miranda et al.) and :291 (§6.C table 'compilation ` · **partially** / novel / fix_needs_change  
  "VeriBench: A benchmark for evaluating language-model capabilities in end-to-end code verification. Proceedings of ICML 2025 AI4Math Workshop"; "compi  
  ↳ fix: Correct the title and author list; replace '12.5–60%' with 'Claude 3.7 Sonnet 12.5%, LLaMA-70B 0%, self-optimizing agent ≈90%' (113 tasks).  
  ↳ verifier: md:528 prints 'VeriBench: A benchmark for evaluating language-model capabilities in end-to-end code verification' as the title; that string is a phrase from the abstract, and the real title is 'VeriBe
- **validation-as-proof-L-026** [major, conf 92, L2] `validation-as-proof.md:41 (§1.C 'Douglas et al. effort … no published peer-reviewed paper ` · **confirmed** / novel / fix_ok  
  "The Douglas et al. effort to formalize free quantum field theory at Harvard remains, at time of writing, an in-progress program … no published … pape  
  ↳ fix: Replace the Douglas (n.d.) entry with arXiv:2607.06379; rewrite §1.C; add a §6.F sibling paragraph: 'Douglas (2026) — explicit named physical postulat  
  ↳ verifier: unchanged; add that md:41's claim is date-stamped 'as of the May 2026 cutoff' and so was accurate when written - the edit is a live-page refresh, not a correction - and that the Douglas abstract's Cla
- **validation-as-proof-L-030** [major, conf 85, L1] `validation-as-proof.md:576 (References, Wheeler 1990)` · **confirmed** / novel / fix_needs_change  
  "Wheeler, J. A. (1990). Information, physics, quantum: The search for links. In W. H. Zurek (Ed.), Complexity, entropy, and the physics of information  
  ↳ fix: Either cite the Feynman and Computation reprint (Hey, A. J. G. (Ed.), Feynman and Computation, Perseus 1999 / CRC 2018, ch. 19, pp. 309–336, DOI 10.12  
  ↳ verifier: md:576 (+ index.html:425 + bundle) grafts the Feynman and Computation reprint's pagination (pp. 309-336, per Crossref 10.1201/9780429500459-19) onto the Zurek 1990 Addison-Wesley volume. Papers/awaren
- **validation-as-proof-L-031** [major, conf 88, L2] `validation-as-proof.md:45 (§1.C), :269-273 (§6.A 'Bobbin's named gap'), :316 (§6.F 'no emp` · **confirmed** / novel / fix_ok  
  "Bobbin et al. (2024) explicitly named the empirical-anchoring gap and did not fill it"; "Bobbin et al. — closest analog by language and intent; expli  
  ↳ fix: Add LeanBET to §1.C/§6.A/§6.F: 'Josephson's group has since (LeanBET, May 2026) built an executable, verified BET pipeline over experimental isotherms  
  ↳ verifier: unchanged, with two precisions for the wording: the single non-machine-precision case is a 0.03% deviation on the UiO-66 dataset (not a failure), and LeanBET's external check is against a Python refer

### yang-mills__core — 49 findings (1 critical, 25 major, 21 minor, 2 enhancement) · verified

- **yang-mills-C-001** [critical, conf 97, L2] `Papers/yang-mills/index.html:514 (§3 Step 2 Lean anchor); drafts/03-dag.tex; dashboard/src` · **confirmed** / novel / fix_needs_change  
  "the well-definedness of the Wilson partition function is captured by wilsonAction_continuous composed with Haar-measure integrability inherited from   
  ↳ fix: Replace with a declaration that exists (e.g. wilsonAction_continuum_limit, or the actual partition-function definition in MassGapFromLattice.lean if o  
  ↳ verifier: Same defect; sharpen the fix. `wilsonAction_continuum_limit` is NOT a substitute -- it is a continuum-limit statement, not a well-definedness-of-Z statement, and swapping one name for a differently-sh
- **yang-mills-C-002** [major, conf 95, L2] `Papers/yang-mills/index.html:426, 415, 418 (§1 'The lone orange is informative', Fig. 1 ca` · **confirmed** / novel / fix_ok  
  "The single orange node in Figure 1 is mass_gap_lattice, declared in PhysProof/Targets/MassGapFromLattice.lean. Its status is ready ... mass_gap_latti  
  ↳ fix: Say 'the .sorry-db target node mass_gap_lattice (tracking PhysProof/Targets/MassGapFromLattice.lean)' and name the actual Lean statement it tracks (la  
  ↳ verifier: Confirmed as stated. Two extra surfaces the fix must touch: index.html:179 ('Orange nodes (1, the lone mass_gap_lattice) are ready') and :418 ('The lone orange node, mass_gap_lattice, is a lattice-str
- **yang-mills-C-003** [major, conf 92, L2] `Papers/yang-mills/index.html:458 (C1), 432, 179; Fig. 1 source caption at :413; :1601 (Con` · **confirmed** / novel / fix_ok  
  "The graph is a directed acyclic structure whose vertices are Lean 4 modules, whose edges are kernel-checked import statements" / "the kernel-checkabl  
  ↳ fix: Rewrite C1/§1 to say vertices are .sorry-db tracking targets and edges are declared blockedBy dependencies; drop 'kernel-checked import statements' an  
  ↳ verifier: Confirmed. One correction to the evidence: the project memory `phantom_blockers` is about the SORRY-level `blocked_by` field, not the NODE-level `blockedBy` the generator walks; I verified the node-le
- **yang-mills-C-004** [major, conf 96, L2] `Papers/yang-mills/index.html:179, 418, 428, 430, 436 vs :415 and :490` · **partially** / partially / fix_ok  
  §1: "Yellow nodes (10) are named-open: each carries a tracked sorry with a retirement plan"; "The retirement plans are the yellow ones"; "Where it say  
  ↳ fix: Apply the V0.2 yellow correction to the five §1 paragraphs (and the matching drafts/01-introduction.tex), or remove the false 'corrected §1' claim at   
  ↳ verifier: Same defect, corrected locations: the false gloss survives at index.html:179, :418 and :436 (three paragraphs, not five); :428/:430 need a lighter touch. Mirror in drafts/01-introduction.tex and dashb
- **yang-mills-C-005** [major, conf 93, L2] `Papers/yang-mills/index.html:428 (§1), :415 (caption), :536 (Step 4)` · **confirmed** / novel / fix_ok  
  "The ten yellow nodes in Figure 1 cluster in the Pregeometry sub-tree ... The quantum-field-theoretic spine of the pillar (§§3, 6) is uniformly green"  
  ↳ fix: State '8 of the 10 yellow nodes are Pregeometry; the other two are margolus_levitin_foundations (info-thermo) and symmetry_recovery (Constructive QFT)  
  ↳ verifier: Confirmed as stated. The fix should also reconcile :415's caption ('concentrated in the Pregeometry cluster (structural adjacency, not YM-core)') which carries the same 10-vs-8 slip, and note that Sym
- **yang-mills-C-006** [major, conf 95, L2] `Papers/yang-mills/index.html:128, 415, 420, 474 (C7)` · **confirmed** / novel / fix_ok  
  "the command python3 scripts/release-audit.py --pillar yang-mills returns the verdict map underlying Figure 1 in under 50 ms" / "Every claim in this p  
  ↳ fix: Attribute Figure 1 to scripts/render-figure1-yang-mills.py (or a documented .sorry-db query) and restrict the release-audit.py claim to what it prints  
  ↳ verifier: Confirmed. One refinement to the finder's input-file point: C7 (:474) lists four JSON files while the script opens five (docs/pillar-criteria.json is the fifth and is the one that actually drives the 
- **yang-mills-C-007** [major, conf 95, L2] `Papers/yang-mills/index.html:548 (Step 5), :746 (§6.1 'status=open'), :1018 (§6 closing), ` · **confirmed** / partially / fix_ok  
  Five places say lattice_to_wightman_unconditional_strong 'remains open' / 'is open' / 'status=open'; §12 :1536 (V0.2 correction) says it closed in ses  
  ↳ fix: Propagate the :1536 correction to :548, :746, :1018, :1282 and the §12 heading (rename to 'The strong form closed at the declared witness level; the i  
  ↳ verifier: Confirmed, with six locations not five (:548, :746, :1018, :1282, the §12 heading at :1532, and :1534). The fix is right and should add the axiom disclosure: the closure runs through os_reconstruction
- **yang-mills-C-010** [major, conf 85, L2] `Papers/yang-mills/index.html:175; drafts/01-introduction.tex:22-23` · **confirmed** / novel / fix_needs_change  
  "Glimm and Jaffe's program [Glimm & Jaffe 1987] closed the 2- and 3-dimensional cases under stringent assumptions; the 4-dimensional case sits beyond   
  ↳ fix: 'Glimm and Jaffe's programme constructed scalar φ⁴ theories in 2 and 3 dimensions; for gauge theories only the 2-D case is under rigorous control (Dri  
  ↳ verifier: Confirmed defect; the fix needs one change. The finder's replacement adds three citations (Driver 1989, Sengupta 1997, Levy 2003) that are NOT in Papers/yang-mills/refs.bib -- I checked, and the file 
- **yang-mills-C-012** [major, conf 95, L2] `Papers/yang-mills/index.html:126, 179, 415, 418, 458 ('at HEAD', 'at the present commit', ` · **confirmed** / partially / fix_ok  
  "The Yang-Mills pillar subgraph at HEAD: 109 nodes ... 97 green, 10 yellow, 1 orange, 1 red"; "Every claim in this paper is reproducible at HEAD"  
  ↳ fix: Replace every 'at HEAD' / 'present commit' with 'at pin 9a75b26f6 (session 447)' and add one sentence giving the HEAD-of-revision recount.  
  ↳ verifier: Confirmed. Add a defect the finder missed inside the same V0.2 note: index.html:684 says re-running the generator today prints '109 nodes' against 'a graph that now has 113'. 113 is the HEAD GREEN cou
- **yang-mills-C-013** [major, conf 93, L2] `Papers/yang-mills/index.html:464 (C3), :1040 (§7 Spotlight preamble), :436, :1524 (§12 'Th` · **confirmed** / partially / fix_ok  
  "Fifty axioms declared in files under yang-mills.scope_paths carry retirement plans naming a target PhysProof file and a rough LOC estimate ... Every   
  ↳ fix: State the split honestly: '11 L2 axioms carry charter retirement plans (file + LOC); 3 L3 are physics-standard references; 36 L4 are frontier-research  
  ↳ verifier: Confirmed, with the exact split 11 L2 / 3 L3 / 36 L4 (the finder's 'at most 11-14' is right but the number is exactly 11). The L3 three are mathlib_debt_limit_cluster_decomposition, mathlib_debt_limit
- **yang-mills-C-014** [major, conf 92, L2] `Papers/yang-mills/index.html:680 (§5 Rendering)` · **confirmed** / novel / fix_ok  
  "Each commit to the main branch triggers a CI step that regenerates .sorry-db, the four detector reports, .proof-kind-summary.json, .axiom-stratificat  
  ↳ fix: Replace with: 'The data files are regenerated by the session close-out (`make end`) and the bundle is deployed by `make deploy`; the live dashboard re  
  ↳ verifier: Confirmed as stated; the proposed replacement text is accurate. One addition: the same paragraph's downstream claims at :1411 ('The dashboard tracks HEAD continuously') and :700 ('the dashboard reflec
- **yang-mills-C-015** [major, conf 94, L2] `Papers/yang-mills/index.html:598 (Step 10 'Classifier verdict: axiom-discharged') vs :718,` · **confirmed** / novel / fix_ok  
  Step 10: yang_mills_existence_and_mass_gap_unconditional "Classifier verdict: axiom-discharged (the unconditional companion is honestly named-axiom-di  
  ↳ fix: Step 10: 'classifier verdict: genuine (a known detector limit — the body destructures constructive_yang_mills_existence_axiom, so substantively it is   
  ↳ verifier: Confirmed, with one scoping correction: yang_mills_existence_and_mass_gap_unconditional is NOT one of the nine §6 companions (§6.1-§6.9 are lattice_to_wightman, ym_reflection_positive, yang_mills_cont
- **yang-mills-C-016** [major, conf 92, L2] `Papers/yang-mills/index.html:134 (abstract), :449 (C2), :460, :1024` · **partially** / novel / fix_needs_change  
  "proved nine of its supporting capstones sorry-free" / "≥ 9 sorry-free unconditional companion theorems ... lake build" / "no theorem's body is naked   
  ↳ fix: Abstract/C2: 'nine sorry-free unconditional companions, seven of which close through named project axioms (the axiom carries the content); two are axi  
  ↳ verifier: Same defect, corrected numbers: index.html:134 ('proved nine of its supporting capstones sorry-free'), :449 (C2), :460 and :1024 should read 'nine sorry-free unconditional companions, SIX of which clo
- **yang-mills-C-017** [major, conf 93, L3] `Papers/yang-mills/index.html:893, :899, :903 (§6.6); :1127 (§7 #8 mathlib_debt_limit_kerne` · **confirmed** / novel / fix_ok  
  "The latter verification is where weighted_stepFun_L2_convergence becomes the named-referent blocker (Layer 1)" ... "The named *_continuous-form varia  
  ↳ fix: Add a V0.3 note: 'weighted_stepFun_L2_convergence was kernel-refuted in s800 (weighted_stepFun_L2_convergence_refuted); stones_theorem_forward's closu  
  ↳ verifier: Confirmed as stated. Two refinements. (a) The paper is a July-2026 document and the s800/s803 refutations predate it, so this is a publication-time defect, not drift. (b) The pillar-criteria.json half
- **yang-mills-C-018** [major, conf 90, L2] `Papers/yang-mills/index.html:783-807 (§6.3), :718, :1024` · **confirmed** / novel / fix_ok  
  yang_mills_continuum_limit_unconditional: "status=done, proof_kind=genuine"; counted among the nine genuine companions  
  ↳ fix: Re-label §6.3 as inhabitation-only (six-bucket classifier, s888) and reduce the 'nine genuine' to eight, or state the count under the five-bucket clas  
  ↳ verifier: Confirmed. The fix is right and should take the second branch it offers, not the first: do NOT silently reduce 'nine genuine' to eight -- state both classifiers ('genuine under the five-bucket classif
- **yang-mills-C-019** [major, conf 90, L2] `Papers/yang-mills/index.html:1000, :1006, :1008 (§6.9)` · **confirmed** / novel / fix_needs_change  
  "(2) the mass gap implies colour confinement [Glimm & Jaffe 1987, Ch. 18]"; "The SSH model is a real condensed-matter Hamiltonian [Glimm & Jaffe 1987,  
  ↳ fix: Cite SSH 1979 for the model; drop the GJ Ch. 18 confinement claim or rephrase as 'is expected to accompany' with a lattice-gauge reference (e.g. Wilso  
  ↳ verifier: Confirmed on all three, with one change to the fix. The proposed replacement for (b) -- 'is expected to accompany' with Wilson 1974 / Seiler 1982 -- still asserts a physical linkage the Lean chain doe
- **yang-mills-C-027** [major, conf 96, L2] `Papers/yang-mills/index.html:1274 (§8 'Relationship to §3 step 10') vs :418 (§1 V0.2 corre` · **confirmed** / novel / fix_ok  
  §8: "Steps 1 through 9 are green or yellow ... a ready node awaiting final-assembly proof (step 2 via mass_gap_lattice, the lone orange)". §1 :418 cla  
  ↳ fix: Rewrite :1274 to match :418 ('mass_gap_lattice is a lattice-strand target inside §6.1, not a DAG step; steps 1-3 and 5-9 are green, step 4 yellow') an  
  ↳ verifier: Confirmed as stated. The proposed replacement is right; add that step 2's own §3 entry (:514) is where the green verdict lives, so §8 should simply point there rather than re-narrating the colour. Mir
- **yang-mills-C-028** [major, conf 93, L2] `Papers/yang-mills/index.html:1036, :1103-1112 (§7 #6), :1187 (table row stones_theorem_bij` · **confirmed** / novel / fix_ok  
  "The Yang-Mills pillar declared fifty named-open axioms in its scope_paths at the pin commit ..., ten of which are spotlighted below" — spotlight #6 i  
  ↳ fix: Either replace #6 with an in-scope axiom (e.g. mathlib_debt_limit_temperedness or cubitt_perez_wolf_encoding_computable, both in the fifty) or say 'te  
  ↳ verifier: Confirmed. The finder's replacement candidates check out: mathlib_debt_limit_temperedness (L3, ThermodynamicLimit.lean) and cubitt_perez_wolf_encoding_computable (L2, Targets/SpectralGapUndecidability
- **yang-mills-C-030** [major, conf 90, L2] `Papers/yang-mills/index.html:1127-1140 (§7 #8), :1191-1192 and :1198 (table rows)` · **confirmed** / partially / fix_ok  
  "#8 mathlib_debt_limit_kernel_weak_star — 7 YM-uses ... Retirement plan. New PhysProof/Analysis/Measure/WeightedBanachAlaoglu.lean, ~250 LOC"; table r  
  ↳ fix: Add per-row status notes in a V0.3 pass: '#8 retired <session>'; 'horizontalLift_ode_* withdrawn s840 — the pair was jointly inconsistent'; 'courant_f  
  ↳ verifier: Confirmed, with the allowlist correction: the courant_fischer hold is recorded in .modesty-allowlist.json, not in META/audit-2026-09-03/raw/mechanical-baseline.txt (that file only reports the hit). Th
- **yang-mills-C-031** [major, conf 95, L1] `Papers/yang-mills/index.html:1282 (§8 forward pointer), :1534-1538 (§12), :1587 (Future wo` · **confirmed** / novel / fix_needs_change  
  "lattice_to_wightman_unconditional_strong (a stricter variant requiring stronger continuity and convergence assumptions)"; §12: "requires stronger con  
  ↳ fix: '(a stricter variant whose conclusion additionally asserts a non-zero two-point function, ruling out the trivial-vacuum witness)'.  
  ↳ verifier: Confirmed; the replacement wording is right. Two changes. (a) Autonomy is L2, not L1: this rewrites three paragraphs of §12 plus a Future-work item and a §8 forward pointer -- it is a content change, 
- **yang-mills-C-033** [major, conf 92, L1] `Papers/yang-mills/index.html:1340 (§9 'Anchoring as constraint'); revision history :1626` · **confirmed** / novel / fix_ok  
  "The 33% axiom-experiment coverage figure — roughly 41 of the 123 project axioms at the pin commit have at least one tightly-coupled experimental benc  
  ↳ fix: '35 of the 123 project axioms at the pin (28.5 %; 50.4 % of the 62 axioms with any downstream use)'. Also the pin README's '~33%' should be reconciled  
  ↳ verifier: Confirmed; use the proposed replacement verbatim -- '35 of the 123 project axioms at the pin (28.5 %; 50.4 % of the 62 axioms with any downstream use)'. Note the 33 % figure ALSO appears twice more in
- **yang-mills-C-034** [major, conf 90, L2] `Papers/yang-mills/index.html:1330 (§9 'The falsifier coupling')` · **confirmed** / novel / fix_ok  
  "The session-273-onwards convention is that any theorem at the physics-extended (L4) level of axiom-stratification.py must name at least one Popper fa  
  ↳ fix: Delete the sentence or restate the actual rule (L4 = frontier-research registry membership; experiment coverage is measured separately by axiom-depend  
  ↳ verifier: Confirmed as stated. Take the second branch of the fix (restate the actual rule) rather than deleting: the paragraph's surrounding point -- that the physics-extended layer is where empirical coupling 
- **yang-mills-C-035** [major, conf 92, L2] `Papers/yang-mills/index.html:1332 (§9 falsifier coupling, 'Outward') vs :1316` · **confirmed** / novel / fix_ok  
  "The glueball benchmark constrains M to within roughly ±50 MeV of the lattice estimate; an analytical proof yielding a continuum M outside this range   
  ↳ fix: Replace with: 'The benchmark's Lean bound is (0, ∞); it falsifies only a non-positive gap. The 1.71 GeV value is context, not a constraint on the Clay  
  ↳ verifier: Confirmed; one evidence correction. The instance is at GlueballTest.lean:361, not :277 (:277 is pion_mass_pdg), and the finder's 'two mutation falsifiers use Icc 0 (1/2) and Icc 3 5' did NOT reproduce
- **yang-mills-C-040** [major, conf 92, L2] `Papers/yang-mills/index.html:1448, :1459 (row 6), :1476 (row 21)` · **confirmed** / novel / fix_ok  
  "Ten rows are 'addressed' (sorry-free, classifier-genuine Lean theorems matching the Eriksson intent)" — including row 6 "Bakry–Émery curvature Ric(SU  
  ↳ fix: Demote rows 6 and 21 to 'stub (value asserted by definition)' and recount (8/21/8/2), or prove them: card of the hyperoctahedral group as Fintype.card  
  ↳ verifier: Confirmed, with corrected line numbers (SpecialOrthogonalGroup.lean:2203, not :2175; SymmetryRecovery.lean:340, not :317) and one strengthening: the Lean source ALREADY says row 6 is not addressed, in
- **yang-mills-C-041** [major, conf 93, L2] `Papers/yang-mills/index.html:1544, :1548, :1554, :1560 (§12 'Witness depth (declared vs in` · **confirmed** / novel / fix_ok  
  §6.1: "The declared witness is the lattice measure on a finite-volume lattice with a compact gauge group, parameterised over a Haar measure ... The ga  
  ↳ fix: Rewrite the four paragraphs from the Lean statements: declared witnesses are (6.1) zero Schwinger functions + OS axiom, (6.3) constant gap 1, (6.6) su  
  ↳ verifier: Confirmed on all four, and this is the most consequential finding in the unit after C-003: §12's witness-depth audit is the paper's own honesty instrument, and it is describing theorems the paper does
- **yang-mills-C-049** [major, conf 85, L2] `Papers/yang-mills/index.html:1422, :1432 (§11), :1638 (refs); refs.bib:201-213 eriksson_ma` · **partially** / novel / fix_ok  
  "The Master Map is Lluis Eriksson's A 29-test audit for constructive 4D Yang-Mills mass gap, viXra:2602.0117v2 [Eriksson 2026], dated February 2026 ..  
  ↳ fix: Cite the GitHub repository (with commit hash) as the primary source, quote the repo's own title for the Master Map, drop the viXra identifier unless i  
  ↳ verifier: Confirmed on the identifier and title; drop the 'Papers 86-90' clause from the finding and from the fix -- the paper reproduces its source's own wording there and narrowing it would be an over-correct

### yang-mills__literature — 21 findings (3 critical, 6 major, 8 minor, 4 enhancement) · verified

- **yang-mills-L-001** [critical, conf 97, L1] `Papers/yang-mills/refs.bib entry balaban_1989 (doi field); served index.html References 'B` · **confirmed** / novel / fix_ok  
  Balaban, T. (1989). Large field renormalization. II: localization, exponentiation, and bounds for the R operation. Communications in Mathematical Phys  
  ↳ fix: Replace doi with 10.1007/BF01238433 in refs.bib, rebuild index.html and the dashboard bundle; add the DOI to the V0.3 revision-history list.  
  ↳ verifier: Unchanged in substance. Surfaces the fix must touch, verified by grep -rl 'BF01237142': Papers/yang-mills/refs.bib:324, Papers/yang-mills/index.html:1630, dashboard/src/assets/yang-mills-paper.js (sin
- **yang-mills-L-002** [critical, conf 95, L1] `Papers/yang-mills/refs.bib entry pdg_2024; served References 'Particle Data Group, Workman` · **confirmed** / novel / fix_needs_change  
  Particle Data Group, Workman, R. L., Burkert, V. D., et al. (2024). Review of particle physics (2024 update). Progress of Theoretical and Experimental  
  ↳ fix: Decide which edition ParticleZooTest.lean actually draws from (check the file's own citations); cite it correctly: either 'Navas, S. et al. (Particle   
  ↳ verifier: The finder left the edition open ('decide which edition ParticleZooTest.lean draws from'); the repo already answers it. PhysProof/Validation/ParticleZooTest.lean:14,32,45,58,84 all read 'S. Navas et a
- **yang-mills-L-010** [critical, conf 95, L2] `Papers/yang-mills/refs.bib entry eriksson_master_map_2026; served index.html §11 (ymL.txt ` · **confirmed** / novel / fix_ok  
  Eriksson, Ll. (2026). Master Map: a 29-test audit for constructive 4D Yang-Mills mass gap. viXra preprint 2602.0117v2.  
  ↳ fix: Split into two entries with the real titles, host ai.vixra.org, and version dates: eriksson_master_map_2026 -> ai.viXra:2602.0096v2 (navigation guide,  
  ↳ verifier: Fix is right and should be extended with one fact the finder did not have. The 2602.0096 v2 abstract (2026-07-07, i.e. nineteen days BEFORE PhysProof V0.2) states that it 'explicitly withdraws any unc
- **yang-mills-L-003** [major, conf 95, L1] `Papers/yang-mills/refs.bib entry brydges_federbush_1976; served References 'Brydges, D., &` · **confirmed** / partially / fix_ok  
  Brydges, D., & Federbush, P. (1976). The cluster expansion in statistical mechanics. Communications in Mathematical Physics, 49, 233–246. doi:10.1007/  
  ↳ fix: Replace doi with 10.1007/BF01608729; rebuild surfaces.  
  ↳ verifier: Unchanged. Surfaces: Papers/yang-mills/refs.bib:316, Papers/yang-mills/index.html:1632, dashboard/src/assets/yang-mills-paper.js. Closing this also discharges one of the five entries the s738 audit de
- **yang-mills-L-007** [major, conf 90, L2] `served index.html §7 axiom table, row os_reconstruction_with_mass_gap_and_nontriviality_ax` · **confirmed** / novel / fix_ok  
  Bibliographic referent. Osterwalder & Schrader ...; Glimm & Jaffe ...; Nelson, J. Math. Phys. 14 (1973), 1373–1378.  
  ↳ fix: Replace with 'Nelson, E. (1973). Construction of quantum fields from Markoff fields. J. Funct. Anal. 12, 97–112. doi:10.1016/0022-1236(73)90091-8' (ve  
  ↳ verifier: Unchanged in substance; the replacement DOI is verified correct. Autonomy L2 is right: the two Lean occurrences are inside docstrings/comments, not statements, so no Core-Principle-5 exposure. Surface
- **yang-mills-L-011** [major, conf 88, L2] `served index.html §11 (ymL.txt line 679); drafts/10.5-eriksson.tex` · **confirmed** / novel / fix_ok  
  It packages a constructive proof programme for 4D SU(N) Yang-Mills as a sequence of 29 mechanical audit tests grouped into five papers (Papers 86–90 i  
  ↳ fix: Rewrite: '29 deterministic tests in seven categories, of which eight core-chain tests track Papers 86–90 (…)'; move the five-stage description to the   
  ↳ verifier: Fix is right; narrow it. Keep 'Papers 86-90 in Eriksson's numbering' -- it matches the README's test prefixes. Change only the false structural claim: '29 deterministic tests in seven categories, of w
- **yang-mills-L-012** [major, conf 90, L2] `served index.html §6.6 'What is unique about PhysProof's Stone's theorem' (ymL.txt line 36` · **confirmed** / novel / fix_needs_change  
  Mathlib has Stone's theorem for bounded self-adjoint operators (which is essentially the matrix exponential), and partial scaffolding for the unbounde  
  ↳ fix: Replace with: 'Mathlib (v4.30.0-rc1) has the exponential map selfAdjoint.expUnitary in a C*-algebra but no Stone theorem in either direction and no pr  
  ↳ verifier: Confirmed, but the replacement wording over-corrects in the other direction and should be tightened. Mathlib at the pin DOES carry the continuous functional calculus and the spectral/diagonalization t
- **yang-mills-L-013** [major, conf 93, L2] `served index.html §8 charter layers (ymL.txt lines 585-587, 593: Layer 3 'Minlos's theorem` · **confirmed** / partially / fix_needs_change  
  Layer 3 — Measure theory on infinite-dimensional spaces … Minlos's theorem … New build. Layer 4 — … the free scalar field of mass m > 0 as a Gaussian   
  ↳ fix: Cite arXiv:2603.15770 and OSforGFF v3.2 in §8; relabel Layers 3/4 'Port with attribution (OSforGFF; toolchain ≥ 4.33 required)' and Layer 10 'Partial:  
  ↳ verifier: Handled 'partially' rather than novel: the REPO already knows. META/osforgff-audit-2026-08-26.md is a full audit of OSforGFF v3.2 (D5 of prop-2026-08-26-001, approved by Mischa at s888, 'audit-then-po
- **yang-mills-L-015** [major, conf 88, L2] `served index.html §1 (ymL.txt line 36: 'no human-verified construction of a non-trivial 4-` · **confirmed** / novel / fix_ok  
  No human-verified construction satisfying the Wightman or Haag-Kastler axioms exists for any nontrivial gauge theory in four dimensions … no piece of   
  ↳ fix: Add to §8 (and the §11 audit-lenses paragraph) one paragraph: name Faizal–Shabir 2026 as an unverified published claim; state that the paper's DAG giv  
  ↳ verifier: Fix is right AND correctly restrained -- keep it that way. The finding does NOT claim the paper's sentences are false, and the fix must not be written as a retraction: 'no human-verified construction 

### bootstrap__core — 26 findings (1 critical, 14 major, 9 minor, 2 enhancement) · verified

- **bootstrap-C-003** [critical, conf 99, L2] `Papers/bootstrap/index.html:691 (§6.3 The Landauer bridge)` · **confirmed** / partially / fix_needs_change  
  "The Bootstrap pillar inherits this validation through the ThermoBitsTest entry in PhysProof/Validation/ThermoBitsTest.lean (the information-thermodyn  
  ↳ fix: Cite the real anchors: `PhysProof/Validation/LandauerTest.lean` (Bérut 2012 Measurement) and `PhysProof/Foundations/InformationThermodynamics/ThermoTr  
  ↳ verifier: Cite PhysProof/Validation/LandauerTest.lean (Berut 2012 Measurement, landauer_erasure_berut: value 1.02, uncertainty 0.07, unit 'kT ln 2') and PhysProof/Foundations/InformationThermodynamics/ThermoTri
- **bootstrap-C-001** [major, conf 98, L2] `Papers/bootstrap/index.html:128 (scope statement), :316 (§1), :587-606 (§5.4 s738 correcti` · **confirmed** / partially / fix_needs_change  
  "#print axioms it_from_bit returns Lean 4's standard trio (propext, Quot.sound, Classical.choice) plus 23 per-declaration native_decide axioms from th  
  ↳ fix: Replace every axiom-closure statement with the observed HEAD output: `it_from_bit depends on axioms: [propext, Classical.choice, Quot.sound]` — pure k  
  ↳ verifier: Replace the axiom-closure sentences with the HEAD output (pure trio) and cite assert_pure_kernel at ItFromBit.lean:362 as the build invariant; re-aim §5.4 as 'the trust boundary that was on the capsto
- **bootstrap-C-002** [major, conf 97, L2] `Papers/bootstrap/index.html:339 (§2 C1), :381 (§3.0 'Reading the verdicts'), :443 (§3.5), ` · **confirmed** / partially / fix_needs_change  
  "§5 ... discloses the single transitive sorryAx that enters via the bitmap native_decide chain" (L339); "the assert_no_sorry regression check at GapCo  
  ↳ fix: Global pass: delete every 'single transitive sorryAx' / 'commented-out guard at GapCorrectness.lean:657' sentence (L339, L381, L443, L451, L502, L566,  
  ↳ verifier: State once: the capstone path is kernel-pure (probe + assert_pure_kernel ItFromBit.lean:362); eleven assert_no_sorry guards active at GapCorrectness.lean:674-684; the native_decide boundary now lives 
- **bootstrap-C-004** [major, conf 95, L3] `Papers/bootstrap/index.html:175 & :313 (fig caption: 'the named boundary is itself a prove` · **confirmed** / novel / fix_needs_change  
  "theorem spectral_gap_undecidable at PhysProof/Targets/SpectralGapUndecidability.lean:560 and its honest companion spectral_gap_halting_reduction_unco  
  ↳ fix: Say exactly: `spectral_gap_undecidable` is a conditional-form theorem (kernel-pure) reducing an ASSUMED CPGW encoding to Mathlib's `halting_problem`;   
  ↳ verifier: Keep the substantive finding: no declaration concludes ¬ComputablePred hasSpectralGap unconditionally, and the 'honest companion' pairing at L345 is mismatched (the companion is of the halting-REDUCTI
- **bootstrap-C-005** [major, conf 97, L2] `Papers/bootstrap/index.html:829 (§8.2), :950 (§10 'The LHV deflection's honest companion i` · **confirmed** / novel / fix_ok  
  "The honest companion — an unconditional it_from_bit_not_LHV_unconditional stating the conjunction without taking the two facts as hypotheses — is nam  
  ↳ fix: State that the unconditional companion is PROVED (s450), kernel-pure, with the explicit witnesses (empty spectrum, gapDetectorUnaryAST, fuel 1200) and  
  ↳ verifier: As proposed. Add: the in-file docstring (DPB:838-850) already narrates the s448->s450 reformulation, so the paper can quote it. Surfaces: index.html L829/L950/L961 + drafts/08-bell.tex, drafts/10-witn
- **bootstrap-C-006** [major, conf 95, L2] `Papers/bootstrap/index.html:828 (§8.2)` · **confirmed** / novel / fix_ok  
  "theorem it_from_bit_not_LHV at Targets/DigitalPhysicsBootstrap.lean:699 takes two hypotheses — the gap-detector correctness hypothesis h_bf (a coroll  
  ↳ fix: Rewrite: 'h_bell is stated in a universal-over-ℕ-angle-index form that bells_theorem does NOT discharge (the CHSH violation lives at irrational angles  
  ↳ verifier: As proposed, with the location fixed to L827. Note the paper cites BellTheorem's path correctly (Physics/Quantum/), only its line numbers drift (224/299/349 -> 242/317/367, see C-013).
- **bootstrap-C-007** [major, conf 95, L2] `Papers/bootstrap/index.html:415 (§3.4 Turing completeness), :343 (§2 C2 'the Turing-comple` · **confirmed** / novel / fix_needs_change  
  "brainfuck_simulates_register_machine_from_zero at line 4336: for every register machine rm and every fuel budget n, the BF program compile(rm) execut  
  ↳ fix: Describe the theorem as 'halting preservation under compilation: for a well-formed RM (≤256 instructions, well-formed register indices, small-register  
  ↳ verifier: Describe it as halting preservation under compilation for well-formed halting RMs, and demote 'proves Turing-completeness of the language' (L316, L343) to 'the halting half of a Turing-completeness ar
- **bootstrap-C-008** [major, conf 96, L2] `Papers/bootstrap/index.html:684-689 (§6.3 The Landauer bridge)` · **confirmed** / novel / fix_ok  
  "at line 454 lifts this to the kernel-bridge theorem landauer_bridge: a kernel computation of n steps on a physical substrate at temperature T > 0 req  
  ↳ fix: State it as: 'landauer_bridge shows the Landauer bound n·T·ln2 is strictly positive for any nonempty kernel computation at T>0 — a sanity lemma; the p  
  ↳ verifier: As proposed. The finder's pointer to §6.2's all_reductions_are_physical paragraph as the right tone is apt. Same three surfaces (index.html, drafts/06-extensions.tex, bundle).
- **bootstrap-C-009** [major, conf 95, L2] `Papers/bootstrap/index.html:928 (§10.1), :326 (§1), :481 (§4)` · **confirmed** / novel / fix_ok  
  "bit_implies_it_unconditional at Targets/ItFromBitBridge.lean:570 (session 258) is the reverse-direction bridge from BF output to spectral gap; at the  
  ↳ fix: Describe the actual statement: 'given a self-adjoint T with spectral measure E whose support is the spectrum, a uniform rational gap Δ₀ on every embed  
  ↳ verifier: State the actual six hypotheses (hrat_in_spec — no irrational-only spectral pockets near 0 — is the sharpest one) and note at L326 that the reverse bridge is sorry-free but not axiom-free. Two indepen
- **bootstrap-C-010** [major, conf 93, L2] `Papers/bootstrap/index.html:126 (dateline '1 in-scope L3 axiom'), :128, :134, :313, :328, ` · **confirmed** / novel / fix_ok  
  "three named L4 physics-extended axioms" (passim); "the axiom-stratification tooling (python3 scripts/axiom-stratification.py) classifies all three at  
  ↳ fix: Replace 'L4 physics-extended' with 'L2 mathlib-debt (in-house build queue)' for the CPGW trio and the private finite-lattice axiom, and 'L3' with 'L2'  
  ↳ verifier: As proposed. Surfaces: 'L4' also appears in six drafts (.tex) files — 01-introduction, 02-contributions (x2), 04-classifier, 07-boundary, 09-reproducibility, 11-conclusion — plus the served bundle. Pr
- **bootstrap-C-011** [major, conf 92, L2] `Papers/bootstrap/index.html:320 (§1), :345 (C3), :789 (§7.4 Retirement plan), :963 (§11)` · **partially** / novel / fix_needs_change  
  "the retirement plan is a paragraph in docs/YANG-MILLS-CONSTRUCTION.md naming a target file and a rough line-of-code estimate" (L320); "co-retire as a  
  ↳ fix: Cite MathLibDebt.lean:385-396 as the retirement-plan location; drop 'Layer 12' (or say the CPGW piece is outside the 15-layer YM stack and sits in the  
  ↳ verifier: Keep only: cite MathLibDebt.lean:385-396 as the retirement-plan location (L320), and note the charter itself does not name CPGW. Keep 'Layer 12' (sourced at MathLibDebt.lean:394). Keep the L963 native
- **bootstrap-C-012** [major, conf 90, L2] `Papers/bootstrap/index.html:175 (§1 'no yellow tile'), :200 & :304-311 (Figure 1 legend: g` · **confirmed** / novel / fix_ok  
  "Of the 31 in-scope nodes, 30 are green ... There is no yellow tile, no orange tile, and no red tile inside the pillar's scope" (L175) vs "The classif  
  ↳ fix: Regenerate Figure 1 from HEAD .sorry-db with the node list printed in the caption (names, not counts), colour the CPGW companion and finite_lattice_ga  
  ↳ verifier: As proposed, plus one counter-fact the finder missed that must not be papered over: .sorry-db classifies spectral_gap_halting_reduction_unconditional as GENUINE, not axiom_discharged, so §1 ('no yello
- **bootstrap-C-013** [major, conf 99, L1] `Papers/bootstrap/index.html — every `File.lean:NNN` citation (≈60 sites; 11× 'ItFromBit.le` · **confirmed** / partially / fix_ok  
  e.g. "it_from_bit at PhysProof/Foundations/ItFromBit/ItFromBit.lean:328" (L128 and 10 more); "gapDetectorUnary_correct at GapCorrectness.lean:325" (×5  
  ↳ fix: Cite declaration names plus a pinned commit SHA; if line numbers are kept, generate them with a pre-publication resolver (extend scripts/lint-name-exi  
  ↳ verifier: As proposed. Two additions: (i) the recommended resolver still does not exist — scripts/resolve-paper-linerefs.py is absent; scripts/lint-name-existence.py (the s738 follow-up) catches fabricated name
- **bootstrap-C-014** [major, conf 97, L1] `Papers/bootstrap/index.html:409 (§3.3 Register machine + compiler)` · **confirmed** / novel / fix_needs_change  
  "The syntactic compatibility lemma compile_eq at line 169 establishes that the compiled BF program's instruction list is the concatenation of the per-  
  ↳ fix: Cite `compile_eq` at TuringComplete.lean:214 (and check its actual statement — `compile rm = [.increment, .loop (compileLoopBody rm)]`-shaped per its   
  ↳ verifier: (i) The fix must also correct index.html:449, which repeats the identical wrong gloss ('compile_eq reduces the compiled BF program to the concatenation of per-instruction blocks by structural inductio
- **bootstrap-C-022** [major, conf 85, L2] `Papers/bootstrap/index.html:123 (subtitle), :134 (abstract), :173 ('the underlying claim h` · **confirmed** / novel / fix_needs_change  
  "Wheeler's 'It from Bit' is now a Lean 4 theorem" / "is no longer philosophy — it is, at the declared depth, a sorry-free Lean 4 theorem"  
  ↳ fix: Abstract/§11: 'a machine-checked correctness theorem for a 102-instruction Brainfuck decision procedure on integer-valued finite spectra, offered as a  
  ↳ verifier: FIX NEEDS CHANGE on the supporting argument, not the conclusion. The finder writes 'any decidable predicate on finite data is decided by some BF program (the paper's own §3.4 Turing-completeness frami

### bootstrap__literature — 19 findings (1 critical, 5 major, 8 minor, 5 enhancement) · verified

- **bootstrap-L-002** [critical, conf 95, L2] `Papers/bootstrap/refs.bib entry boyer_moore_1994; index.html:938 and :987 ('Boyer & Moore ` · **confirmed** / already_handled / fix_ok  
  Boyer, R. S., & Moore, J. S. (1994). ACL2: an industrial strength version of Nqthm. Proceedings of the Eleventh Annual Conference on Computer Assuranc  
  ↳ fix: Replace with @inproceedings{kaufmann_moore_1996, author={Kaufmann, M. and Moore, J S.}, title={{ACL2}: An industrial strength version of {Nqthm}}, boo  
  ↳ verifier: Severity corrected from 'critical' to 'major' -- it is a bibliographic misattribution in an unpublished predraft affecting no kernel-checked claim, and it duplicates the already-filed BS-02. Cite META
- **bootstrap-L-001** [major, conf 92, L2] `Papers/bootstrap/drafts/08-bell.tex (subsection 'The objection'); index.html:819; refs asp` · **confirmed** / novel / fix_ok  
  Quantum mechanics predicts and experiment confirms [Aspect, Dalibard & Roger 1982; Hensen et al. 2015] the Tsirelson value S = 2*sqrt(2) ~ 2.83.  
  ↳ fix: Rewrite: 'Quantum mechanics predicts S = 2*sqrt(2) ~ 2.83 (the Tsirelson bound); experiment violates the classical bound |S| <= 2 -- Aspect et al. 198  
  ↳ verifier: Same defect, same severity (major), same autonomy (L2 -- bootstrap is a non-gated predraft, no Lean statement touched). Two corrections to the finder's fix text: (1) name the Aspect 1982 inequality as
- **bootstrap-L-003** [major, conf 95, L2] `Papers/bootstrap/drafts/07-boundary.tex; index.html:318, :349, :477 ('146-page Nature pape` · **confirmed** / novel / fix_ok  
  This is Cubitt, Perez-Garcia, and Wolf's 2015 result, a 146-page Nature paper that reduces the halting problem to spectral-gap classification ...  
  ↳ fix: Say 'a 2015 Nature letter whose full proof (arXiv:1502.04573, ~150 pp.; published as Forum Math. Pi 10, e14, 2022) reduces...'. Add a @article{cpgw_20  
  ↳ verifier: Confirmed as stated; severity 'major' is right (it mis-describes the primary source of the paper's whole §7 boundary argument, on a live-served page). Two refinements: (1) the finder's location line n
- **bootstrap-L-005** [major, conf 88, L2] `Papers/bootstrap/drafts/06-extensions.tex Section 6.1 and the kernel_simulable_by_bf passa` · **confirmed** / novel / fix_needs_change  
  The Lean 4 kernel [Carneiro 2024] reduces every theorem in the type theory to sequences of five elementary moves: beta, delta, iota, zeta, eta ... The  
  ↳ fix: (1) State: 'PhysProof's KernelReduction inductive abstracts five of the kernel's reduction rules (beta, delta, iota, zeta, eta); the actual kernel's d  
  ↳ verifier: Defect confirmed, severity major upheld, autonomy L2 correct (paper prose only). Required changes to the finding: (1) DELETE the invented quotation 'The remainder is left as future work' and replace i
- **bootstrap-L-008** [major, conf 88, L2] `Papers/bootstrap/drafts/07-boundary.tex lines 152-156 and 272-276; index.html:747 and :789` · **confirmed** / novel / fix_needs_change  
  CPGW combine the Robinson tile machinery and the QPE circuit into a single frustration-free Hamiltonian and use Knabe-style [Knabe 1988] spectral-gap   
  ↳ fix: Rewrite the third layer: 'CPGW combine the Robinson tiling with a Gottesman-Irani [FOCS 2009, doi:10.1109/FOCS.2009.22] translationally-invariant hist  
  ↳ verifier: Defect confirmed, severity major upheld. Corrections required. (1) EVIDENCE: full version has 95 references, not 73; and state plainly that CPGW's full version DOES cite Nachtergaele-Sims and Hastings
- **bootstrap-L-009** [major, conf 93, L2] `Papers/bootstrap/refs.bib muller_1993; index.html:385 and reference entry 'Müller, U. (199` · **confirmed** / novel / fix_needs_change  
  Müller, U. (1993). Brainfuck: an eight-instruction Turing-complete programming language. Original language specification, Zürich. The smallest Turing-  
  ↳ fix: Replace with @misc{muller_1993, author={Müller, U.}, title={brainfuck-2.lha: 240 byte compiler}, howpublished={Aminet, dev/lang/brainfuck-2, released   
  ↳ verifier: Defect confirmed, severity major upheld, autonomy L2 correct. THREE required changes to the fix. (1) The replacement bib entry is right and should be used, but its `title` should be the artefact's own

### gup__core — 35 findings (1 critical, 16 major, 17 minor, 1 enhancement) · verified

- **gup-C-09** [critical, conf 92, L2] `Papers/gup/index.html:624 (also 408)` · **confirmed** / novel / fix_ok  
  "the 16-dimensional chiral spinor of Spin(10) has A = 0 in any of its triangle diagrams because the cubic Casimir of a real or pseudoreal representati  
  ↳ fix: Replace both explanations with: 'A(16) = 0 because so(10) has no independent cubic symmetric invariant (SO(N) is anomaly-safe for all N ≠ 6; Georgi 19  
  ↳ verifier: [major, not critical -- prose only, no kernel claim is affected, but it is the single most referee-visible sentence in the paper] index.html:408 and :624 each give a WRONG reason for A(16)=0: 'trialit
- **gup-C-01** [major, conf 98, L2] `Papers/gup/index.html:108,195,363,414,441,450,459,498,506,626,665,698,729,759,803,845,854,` · **partially** / already_handled / fix_ok  
  Every `file:line` anchor the paper prints, e.g. `anomaly_cancels_su5 at PhysProof/Physics/GUT/AnomalyCancellation.lean:199`, `grand_unified_proof_su5_  
  ↳ fix: Either pin the paper to an explicit commit hash on the title page (the dateline promises one; none is printed) and say every `:NNN` is relative to it,  
  ↳ verifier: [major, drift not fabrication] Papers/gup/index.html prints ~103 `file:NNN` / `line~NNN` anchors that were correct at commit bd41197fb (2026-05-11) and resolve nowhere at HEAD (drift +14 to -194 lines
- **gup-C-02** [major, conf 97, L2] `Papers/gup/index.html:197,371,423,527,964-966,1220,1263,1265` · **confirmed** / novel / fix_ok  
  "The Higgs blocker lives in PhysProof/Physics/GUT/SymmetryBreaking.lean: a real file (32 kB) with 8 open sorrys gating stabilizer_is_standard_model";   
  ↳ fix: Rewrite §1/§2/§3.3/§4/§7 Blocker #1/§11/§12 to record that the Higgs orbit analysis LANDED (stabilizer_is_standard_model proved, kernel-pure) and move  
  ↳ verifier: [major] Papers/gup/index.html:197,423,527,371 say SymmetryBreaking.lean 'carries 8 sorry tokens that gate stabilizer_is_standard_model' and 'assert_no_sorry is disabled at lines 725 and 743'. At HEAD 
- **gup-C-03** [major, conf 96, L2] `Papers/gup/index.html:197,371,432,527,972-974,1220,1263,1265` · **confirmed** / novel / fix_ok  
  "The β-function blocker lives in PhysProof/Physics/GUT/CouplingUnification.lean: a real file (12 kB) with zero sorrys at HEAD ... but no unification c  
  ↳ fix: Replace §3.4/§7 Blocker #2 with the landed content: the kernel-checked non-unification theorems (one-loop, PDG inputs) and the MSSM crossing-scale agr  
  ↳ verifier: [major] Papers/gup/index.html:197,432,527 and §7 Blocker #2 describe CouplingUnification.lean as '12 kB, zero sorrys, but no unification capstone declared -- the blocker is in capstone-stating'. At HE
- **gup-C-04** [major, conf 95, L2] `Papers/gup/index.html:197,371,527,663,667,978-982,1220,1252,1263` · **confirmed** / novel / fix_needs_change  
  "The noSmallSubgroups field remains sorry'd there (topology mismatch blocker), so it propagates here as 1 sorry per instance"; "only the SU(n) → Matri  
  ↳ fix: State that the noSmallSubgroups field is kernel-proved for SU(n) at HEAD and that blocker #3 survives only as a ledger status; fix the quoted docstrin  
  ↳ verifier: [major] Papers/gup/index.html:663-667,527,197 assert the noSmallSubgroups field 'remains sorry'd ... propagates here as 1 sorry per instance', quoting a stale docstring at Targets/GrandUnification.lea
- **gup-C-05** [major, conf 97, L2] `Papers/gup/index.html:120,133,185-187,357,379,568,574,588,958,1137-1150,1169,1261 and Pape` · **confirmed** / novel / fix_ok  
  "The pillar verdict at HEAD is BLOCKED (3 blocker(s)), exit 0" (abstract; repeated ~8 times); §5: "the same exit-code convention (0 on SHAPED, 1 on BL  
  ↳ fix: Print the HEAD verdict verbatim (`BLOCKED (1 blocker(s))`, exit 1) or pin a commit; delete the 'exit 0' claims and the self-contradictory sentence at   
  ↳ verifier: [major] The paper's headline reproducibility claim is false in both halves. (a) COUNT: `release-audit.py --pillar gup` at HEAD returns BLOCKED (1 blocker(s)) -- higgs_mechanism and beta_function_coupl
- **gup-C-06** [major, conf 96, L2] `Papers/gup/index.html:133,353,369,833-837,952,1222,1196` · **confirmed** / already_handled / fix_ok  
  "eleven named-open axioms in scope (7 at L3 mathlib-debt, 4 at L4 physics-extended)"; §7: "A HEAD enumeration via grep -rnE \"^(private |noncomputable  
  ↳ fix: Recount to 12 = 1 L2 + 6 L3 + 5 L4; add a row for Spin10SpinorAnomalyFreeHolds.placeholder (referent Georgi 1982 Ch. 29 / Bilal §5; retirement: in-hou  
  ↳ verifier: Duplicate of GP-02 (META/papers-accuracy-audit-2026-07-26.md:212). Still live and still unamended at HEAD: Papers/gup/index.html:125,133,353,369,833,835,837,952,1222 say 'eleven axioms = 7 L3 mathlib-
- **gup-C-08** [major, conf 97, L2] `Papers/gup/index.html:414,500,519,624,630,717,727,731` · **confirmed** / novel / fix_ok  
  "anomaly_cancels_spin10_spinor (line~282, A(16)=0 by definitional unfolding)"; classifier table: `anomaly_cancels_spin10_spinor | done | genuine`; "Bo  
  ↳ fix: Reclassify anomaly_cancels_spin10_spinor as axiom-discharged (L4 placeholder), update the displayed Lean of the Spin(10) companion, add the placeholde  
  ↳ verifier: [major] Papers/gup/index.html:414,500,519,624,630,717,731 present anomaly_cancels_spin10_spinor as sorry-free/genuine/'A(16)=0 by definitional unfolding'. Since s647 it is an axiom discharge: `theorem
- **gup-C-10** [major, conf 97, L2] `Papers/gup/index.html:453,459,538-560 (headline text),771-801,1254` · **confirmed** / novel / fix_ok  
  Bootstrap companion displayed as `(∃ Δ_qcd : ℝ, 0 < Δ_qcd) ∧ ... (∃ (n : ℕ), n = 95) ∧ ...`, with physics meaning "a Brainfuck program of length 95 de  
  ↳ fix: Replace the displayed statements and §3.7/§6.6 prose with the s647 versions; state explicitly that the pre-s647 conjuncts 1 and 3 were inhabitation-on  
  ↳ verifier: [major] Papers/gup/index.html §6.6 (:771-805) and §3.7 (:453-459) display the pre-s647 conjuncts of grand_unified_bootstrap_unconditional -- `(exists Delta_qcd, 0 < Delta_qcd)` and `(exists n : N, n =
- **gup-C-11** [major, conf 95, L3] `Papers/gup/index.html:602,673-691,696,1248 ; PhysProof/Targets/GrandUnification.lean:619-6` · **confirmed** / novel / fix_ok  
  "each companion states the same conclusion as a conditional-form headline but does not take the conclusion as a hypothesis"; displayed signature `theo  
  ↳ fix: Paper: name conjunct 4 as conditional-form in §4/§6.3/§11.3. Lean (L3, statement change): drop the three binders from grand_unified_proof_su5_uncondit  
  ↳ verifier: [major, L3] Conjunct 4 of grand_unified_proof_su5_unconditional (GrandUnification.lean:619-622, :655) is conditional-form: the symmetry-breaking equivalence enters as the binder `f` and the conclusion
- **gup-C-12** [major, conf 96, L2] `Papers/gup/index.html:604,628,700,731,761,819` · **confirmed** / novel / fix_ok  
  "The full axiom surface visible from #print axioms grand_unified_proof_spin10_unconditional comprises: the kernel classical-logic triple plus Spin10,   
  ↳ fix: Add compact_simple_classification, psu_simple_axiom and Spin10SpinorAnomalyFreeHolds.placeholder to the §6 dependency lists and to §7 (or a 'cross-pil  
  ↳ verifier: [major] index.html:604,700,731,761,819 enumerate the `#print axioms` surface of the GUP capstones and omit three axioms that are actually in every closure. Kernel-verified at HEAD by `lake env lean` +
- **gup-C-13** [major, conf 97, L2] `Papers/gup/index.html:1222,1254 vs 459,523,803-805` · **confirmed** / novel / fix_ok  
  §11: "The Bekenstein verification placeholder is load-bearing for §6.6 specifically — it is the axiom against which grand_unified_bootstrap_unconditio  
  ↳ fix: Rewrite lines 1222 and 1254 to say the placeholder is load-bearing for the conditional headline `grand_unified_bootstrap`, and that the companion repl  
  ↳ verifier: [major] index.html:1222 and :1254 (§11) assert that grand_unified_bootstrap_unconditional is discharged against BekensteinVerificationBoundHolds.placeholder; §3.7 (:459), §4 (:523) and §6.6 (:803-805)
- **gup-C-14** [major, conf 98, L2] `Papers/gup/index.html:1218,1242-1254 vs 108,363,393,602` · **confirmed** / novel / fix_ok  
  §11.1: "The five sorry-free capstones of §6 cover anomaly cancellation, the suEquiv algebraic bridge, mass-gap universality, the SU(5) Georgi-Glashow   
  ↳ fix: Fix line 1218 to the §6 roster; retitle §11.3's suEquiv paragraph as a scaffolding note or drop it so five items are walked.  
  ↳ verifier: [major] §11.1 (index.html:1218) swaps the Spin(10) capstone for the suEquiv bridge in the five-capstone roster that :363, :393 and :602 all define the other way (and that :363/:602 explicitly exclude 
- **gup-C-15** [major, conf 95, L2] `Papers/gup/index.html:1009,1013 vs 179,338,466` · **confirmed** / novel / fix_ok  
  §8: "the GUP subgraph has fourteen open elements distributed across the graph: eleven yellow nodes for the named-open axioms and three orange-or-yello  
  ↳ fix: Rephrase as 'eleven axioms plus three blockers = fourteen named-open items, of which Figure 1 renders nine as non-green tiles', or recount against HEA  
  ↳ verifier: [major] index.html:1009 conflates axioms with figure NODES: 'eleven yellow nodes for the named-open axioms and three orange-or-yellow nodes for the infrastructure blockers'. Figure 1 has five yellow t
- **gup-C-16** [major, conf 96, L2] `Papers/gup/index.html:356,377,1063,1017,1113,1314 ; PhysProof/Validation/ParticlePhysics/G` · **confirmed** / novel / fix_ok  
  "the weak mixing angle from PDG 2024 [PDG 2024] (sin²θ_W(M_Z) = 0.23121 ± 0.00004 in MS-bar)"; "PDG 2024 [PDG 2024] reports the world average in the M  
  ↳ fix: Either cite PDG 2020 (Zyla et al., PTEP 2020 083C01, doi 10.1093/ptep/ptaa104) for 0.23121, or (L3) refresh the Lean Measurement to 0.23129 ± 0.00004   
  ↳ verifier: [major] index.html:1063 and the code block at :1066-:1070 attribute sin^2(theta_W)(M_Z) = 0.23121 +- 0.00004 to PDG 2024 and display `source := "PDG 2024 MS-bar scheme"`. The Lean was corrected in the
- **gup-C-18** [major, conf 99, L1] `Papers/gup/index.html:1105` · **confirmed** / already_handled / fix_ok  
  "alpha_s_mz_tev_disjoint proves the measurement intervals at M_Z and 1 TeV are strictly disjoint (the M_Z upper edge of 0.1189 sits below the 1 TeV lo  
  ↳ fix: Rewrite: 'the 1 TeV upper edge 0.0923 sits below the M_Z lower edge 0.1171'.  
  ↳ verifier: Duplicate of GP-01 (META/papers-accuracy-audit-2026-07-26.md:204), which was fixed in the Lean docstring and explicitly deferred in the paper. Still live at index.html:1105: 'the M_Z upper edge of 0.1
- **gup-C-20** [major, conf 97, L2] `Papers/gup/index.html:399` · **confirmed** / novel / fix_ok  
  "For the SU(5) Georgi-Glashow embedding the homomorphism is (U, V, e^{iθ}) ↦ diag(e^{−2iθ/3} U, e^{iθ} V) ∈ SU(5), with kernel the discrete subgroup Z  
  ↳ fix: Write the embedding as (U, V, z) ↦ diag(z⁻² U, z³ V) with z ∈ U(1) (equivalently exponents (−2, 3) of the integer hypercharge character), then the sta  
  ↳ verifier: [major] index.html:399 writes the Georgi-Glashow embedding as (U, V, e^{i theta}) -> diag(e^{-2 i theta/3} U, e^{i theta} V). Fractional exponent: the map is not well defined on U(1) (theta only mod 6

### gup__literature — 28 findings (2 critical, 13 major, 12 minor, 1 enhancement) · verified

- **gup-L-001** [critical, conf 95, L2] `Papers/gup/refs.bib @article{pdg_2024} (journal=PTEP 2024(8) 083C01, doi=10.1093/ptep/ptae` · **confirmed** / novel / fix_ok  
  Particle Data Group, Workman et al., 'Review of particle physics (2024 update)', PTEP 2024, 083C01, doi 10.1093/ptep/ptae127  
  ↳ fix: Replace the entry with: author={{Particle Data Group} and Navas, S. and others}, title={Review of Particle Physics}, journal={Physical Review D}, volu  
  ↳ verifier: Same defect, severity critical upheld. Add to the fix's surface list: the rendered reference entry at Papers/gup/index.html:1314 ('doi:10.1093/ptep/ptae127') and the deployed bundle dashboard/src/asse
- **gup-L-003** [critical, conf 88, L2] `Papers/gup/refs.bib @misc{cms_alphas_2015}; cited as [CMS 2015] at index.html:377 and desc` · **partially** / novel / fix_needs_change  
  cms_alphas_2015: 'Measurement and QCD analysis of double-differential inclusive jet cross sections in pp collisions at sqrt(s)=8 TeV and ratios to 2.7  
  ↳ fix: Split into two entries or replace with the real source: @article{cms_alphas_2015, author={{CMS Collaboration}}, title={Measurement of the inclusive 3-  
  ↳ verifier: Downgrade to major, category citation-source-mismatch. Defect as verified: refs.bib cms_alphas_2015 carries year=2015 against a 2017 paper, and cites a different CMS paper than the Lean anchor (Asympt
- **gup-L-002** [major, conf 92, L2] `index.html:377 (C6), :1017, :1064 ('PDG 2024 reports the world average in the MS-bar schem` · **confirmed** / partially / fix_needs_change  
  the weak mixing angle from PDG 2024 [PDG 2024] (sin^2 theta_W(M_Z) = 0.23121 +- 0.00004 in MS-bar)  
  ↳ fix: Either (a) relabel to PDG 2020 everywhere in the paper and the quoted code block (matching the Lean anchor as harmonised), or (b) refresh the Lean Mea  
  ↳ verifier: Severity major upheld. Fix must be split by autonomy: option (a) -- relabel the paper prose and the quoted code block to PDG 2020 -- is L2 and is the option that matches HEAD; option (b), refreshing t
- **gup-L-004** [major, conf 90, L2] `Papers/gup/refs.bib @misc{eriksson_master_map_2026} howpublished={viXra preprint 2602.0117` · **confirmed** / novel / fix_ok  
  Eriksson, Ll., 'Master Map: a 29-test audit for constructive 4D Yang-Mills mass gap', viXra preprint 2602.0117v2, 2026  
  ↳ fix: howpublished={ai.viXra preprint 2602.0117v3, \url{https://ai.vixra.org/abs/2602.0117}}; use the actual title 'THE MASTER MAP -- Audit Experiments Repo  
  ↳ verifier: Severity major upheld. Extend the fix's surface list: the rendered reference entry Papers/gup/index.html:1298 prints 'viXra preprint 2602.0117v2' and must change with the bib, as must the three deploy
- **gup-L-005** [major, conf 95, L3] `index.html:854 ('Baez & Huerta ... §5.1 Thm. 1'), :863 ('§5.2'), :883 ('Theorem 3 ... the ` · **confirmed** / novel / fix_ok  
  Baez & Huerta, op. cit., §5.1 Thm. 1: the embedding SU(5) -> Spin(10) lifts ...; §5.2: the Pati-Salam group ... embeds into Spin(10); Theorem 3 (Levi   
  ↳ fix: Correct every Baez-Huerta locator: inclSU5_Spin10 -> B-H §3.2 Thm 2; inclPS_Spin10 -> §3.4 (Thms 4-6); baez_huerta_commutative_axiom -> §3.5 Thm 7 ('T  
  ↳ verifier: Severity major upheld, evidence upheld with one refinement (Thms 8 and 9 are in Section 4, the Conclusion, not §3.5). EXTEND the fix's site list -- the finder missed five more wrong locators in a seco
- **gup-L-006** [major, conf 85, L3] `index.html:863 ('the Pati-Salam group PS ≅ (Spin(6) x Spin(4))/Z2'), :928 ('The structural` · **confirmed** / novel / fix_ok  
  The structural-isomorphism content of the Pati-Salam result: PS ≅ (Spin(6) x Spin(4))/Z2. A theorem in the physics literature  
  ↳ fix: Restate the placeholder's documented content as PS ≅ Spin(4) x Spin(6) (B-H Thm 4) and, separately, that the induced map Spin(4)xSpin(6) -> Spin(10) h  
  ↳ verifier: Severity major upheld, confidence raisable to 95 now that PatiSalamGroup is confirmed to be the bare product. Location corrected: the opaque Prop and its docstring are at PhysProof/Physics/GUT/PatiSal
- **gup-L-007** [major, conf 92, L2] `index.html:181 ('PhysLean (Tooby-Smith 2024, [Tooby-Smith 2024]; CPC vol. 308, 2025 ...) a` · **confirmed** / novel / fix_ok  
  PhysLean ... already formalises ... the Two-Higgs-Doublet potential stability proof (the first physics-paper-error found via formalisation, in Maniati  
  ↳ fix: Add @misc{tooby_smith_2026_2hdm, author={Tooby-Smith, J.}, title={Formalizing the stability of the two Higgs doublet model potential into Lean: identi  
  ↳ verifier: Severity major upheld; the hedge-stripping half is the sharper defect and should be named first (a hedge removed is an over-claim about someone else's priority). Fix as proposed is correct and does no
- **gup-L-008** [major, conf 93, L2] `index.html:850 (#1 Spin10 retirement plan: 'the Pin(p,q) group as a subgroup of the Cliffo` · **confirmed** / novel / fix_ok  
  The full construction requires real Clifford algebras Cl(p,q), ... the Pin(p,q) group as a subgroup of the Clifford units, and Spin(p,q) as the even-s  
  ↳ fix: Rewrite the #1 retirement plan: 'Mathlib already defines pinGroup/spinGroup as submonoids of the Clifford algebra (Mathlib.LinearAlgebra.CliffordAlgeb  
  ↳ verifier: Severity major upheld; fix as proposed is correct and is an honest re-costing, not a weakening. Two additions. (1) A second, separable defect sits in the same sentence family: index.html:727 says 'Mat
- **gup-L-009** [major, conf 90, L2] `index.html:408 (§3.2: 'A(16)=0 is a consequence of the triality symmetry of Spin(8) and it` · **confirmed** / novel / fix_ok  
  the cubic Casimir of a real or pseudoreal representation vanishes identically [Georgi 1982]  
  ↳ fix: Replace both wrong explanations with: 'A(16)=0 because so(10) admits no totally symmetric cubic invariant (d^{abc}=0 for so(N), N != 6), so every repr  
  ↳ verifier: Severity major upheld and confidence raisable to 97: the correct explanation is already written in the module the paper is describing (AnomalyCancellation.lean:341-345), so the fix is a re-sync to HEA
- **gup-L-010** [major, conf 90, L3] `index.html:980 (Blocker #3: 'no non-trivial subgroup of G is contained in U. This is the c` · **partially** / partially / fix_needs_change  
  This is the conclusion of the Gleason-Yamabe theorem [Gleason 1952, Yamabe 1953] for locally Euclidean topological groups  
  ↳ fix: Rewrite :980: 'NSS is the hypothesis of Gleason's 1952 theorem (NSS locally compact groups are Lie groups); its converse -- every Lie group has NSS --  
  ↳ verifier: Reduce to minor, single defect: index.html:980 states NSS as 'the conclusion of the Gleason-Yamabe theorem' when it is that theorem's hypothesis; :663 and CompactSimple.lean:265-267 already say it cor
- **gup-L-011** [major, conf 85, L2] `index.html:797 ('the mass gap bounds the Bekenstein entropy of a verifying region as S <= ` · **partially** / partially / fix_needs_change  
  the Bekenstein bound in turn limits the computation ... S <= A / 4 G ... named referent Bekenstein 1981  
  ↳ fix: Either cite the holographic bound ('t Hooft 1993 gr-qc/9310026; Susskind 1995 J. Math. Phys. 36 6377; Bousso 1999 JHEP 07 004) for conjunct 4 as state  
  ↳ verifier: Downgrade major -> minor and narrow to one clause. Surviving defect: index.html:797 calls the S in S <= A/(4G) 'the Bekenstein entropy of a verifying region', which names the entropy-to-energy bound's
- **gup-L-019** [major, conf 90, L2] `index.html:620 ('the antisymmetric two-tensor satisfies A(∧²C^N) = N − 4 [Bilal 2008]') an` · **confirmed** / partially / fix_needs_change  
  the three coefficient definitions (anomaly_fundamental, anomaly_antifundamental, anomaly_antisymmetric) ... pin their numerical content against [Bilal  
  ↳ fix: Cite a source that actually tabulates the cubic anomaly coefficients, e.g. Georgi 1982 (Lie Algebras in Particle Physics, ch. on SU(N) anomalies: A(an  
  ↳ verifier: Severity major upheld; scope is WIDER than filed. The bad Bilal locators are also in the Lean, not just the paper: AnomalyCancellation.lean:194 ('Reference: Bilal, Table 1' on anomaly_antisymmetric --
- **gup-L-022** [major, conf 92, L2] `index.html:377,1017,1064,1113 ([PDG 2024] anchors: sin²θ_W, M_Z, α_s, proton-decay bound);` · **confirmed** / partially / fix_ok  
  the weak mixing angle from PDG 2024 ... sin²θ_W(M_Z) = 0.23121 ± 0.00004 ... M_Z = 91.1876 ± 0.0021 GeV ... PDG 2024 reports  
  ↳ fix: (1) Add @article{pdg_2026, author={{Particle Data Group} and Takahashi, F. and others}, title={Review of Particle Physics}, journal={Int. J. Mod. Phys  
  ↳ verifier: Severity major upheld; fix correct, with three refinements. (1) The bib entry should use the Crossref-verified form: author={{Particle Data Group} and Takahashi, F. and others}, journal={Int. J. Mod. 
- **gup-L-025** [major, conf 95, L2] `index.html:181 ('GitHub HEPLean/PhysLean; previously HepLean'), §11 external-audit note; r` · **confirmed** / novel / fix_ok  
  PhysLean ... GitHub HEPLean/PhysLean; previously HepLean ... website physlean.com  
  ↳ fix: Rename throughout to 'Physlib (formerly PhysLean, formerly HepLean; now under leanprover-community, https://github.com/leanprover-community/physlib, h  
  ↳ verifier: Severity major upheld; fix correct. The site list is larger than filed -- the stale name and dead URL appear at index.html:181, :365, :1228 (section heading 'External audit: the PhysLean short-note'),
- **gup-L-026** [major, conf 93, L2] `index.html:181 ('PhysLean ... already formalises the Standard-Model gauge group, the SU(5)` · **confirmed** / novel / fix_ok  
  PhysLean ... already formalises ... the SU(5) Georgi-Glashow group, the Pati-Salam SU(4) × SU(2) × SU(2) embedding  
  ↳ fix: Rewrite :181: 'Physlib formalises the Standard-Model gauge group (with its ℤ₆ quotient), local anomaly cancellation as polynomial-equation systems, th  
  ↳ verifier: Severity major upheld and the defect is WIDER and partly an UNDER-CLAIM, which the finder did not surface. Beyond index.html:181, the same false premise drives three more passages: :1232 lists Physlib

### riemann__core — 33 findings (4 critical, 16 major, 12 minor, 1 enhancement) · verified

- **riemann-C-001** [critical, conf 97, L2] `Papers/riemann/index.html:453 (§3 step 3), :661 (§6.3); drafts/03-dag.tex:165; drafts/06-s` · **confirmed** / novel / fix_ok  
  "Lean anchor: PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean:2626 (spectral_theorem), discharged against the private spectral_theorem_axiom  
  ↳ fix: Rewrite §3 step 3 and §6.3: anchor = PhysProof/Analysis/SpectralTheory/SpectralUniqueness.lean:1810 spectral_theoremB, statement '∃! E : BorelPVM H, R  
  ↳ verifier: CONFIRMED, severity critical is right. Fix is correct and I add: spectral_theoremB is at SpectralUniqueness.lean:1810 (namespace PhysProof.BoundedTransformLift) with statement `(T : UnboundedOperator 
- **riemann-C-002** [critical, conf 96, L2] `Papers/riemann/index.html:125 (header), :133 (abstract), :190, :379 (C2 'the substantive p` · **confirmed** / novel / fix_ok  
  "1 sorry-free unconditional companion in Riemann scope (berryKeatingConjecture_unconditional ...) is the substantive proof the paper offers"; step 7:   
  ↳ fix: Re-frame the headline: drop '1 sorry-free unconditional companion' from header/abstract as a substance claim; state that ∃ H, Nonempty (BerryKeatingOp  
  ↳ verifier: CONFIRMED, critical. Fix is correct and does not weaken any Lean statement (Core Principle 5 respected — it changes only how the paper DESCRIBES the theorem). Autonomy: the finder says L2; the paper-p
- **riemann-C-009** [critical, conf 96, L2] `Papers/riemann/index.html:687 (§6.4 'Mathlib's PNT'), :695, :697; refs 'Mathlib Community ` · **confirmed** / novel / fix_ok  
  "Mathlib4 ships the prime number theorem in the Mathlib.NumberTheory.LSeries.PrimeCounting module [Mathlib Community 2024], derived from the Mathlib.N  
  ↳ fix: Delete the 'Mathlib's PNT' paragraph and the two follow-ups that rest on it (:687, :695 'Mathlib's PNT prioritises…', :697 'which is what Mathlib foll  
  ↳ verifier: CONFIRMED, critical. Fix is correct. One refinement: the fix should also drop or retarget the two DOWNSTREAM sentences that inherit the false premise — :695 'Mathlib's PNT prioritises a minimal-depend
- **riemann-C-010** [critical, conf 96, L2] `Papers/riemann/index.html:640, :648 (§6.2 'Status … 90%-complete … one named Layer 1 retir` · **confirmed** / novel / fix_ok  
  "the bounded-measurable extension closes via the principled Layer 1 axiom weighted_stepFun_L2_convergence at line 1858, whose retirement plan (~200 LO  
  ↳ fix: Rewrite §6.2 Status and §6.3 Status-at-HEAD: name the s800/s803 kernel refutations, classify integralBounded (measurable branch) and stones_theorem_fo  
  ↳ verifier: CONFIRMED, critical. Fix is correct and Core-Principle-5-safe (it strengthens the disclosure). Autonomy: the finder says L2; the half that adds 'warrant-empty' and 'inhabitation-only' to §4's bucket t
- **riemann-C-003** [major, conf 95, L2] `Papers/riemann/index.html:509 (step 10 'classifier-verdict-genuine under the s247 discipli` · **confirmed** / novel / fix_ok  
  "The first tactic is obtain, not exact some_axiom; the axiom-discharge detector no longer flags the body as direct axiom dispatch. The classifier verd  
  ↳ fix: Make §3 step 10, §4 and §11 agree with :539 and with the live classifier: berryKeatingConjecture_unconditional is axiom_discharged (transitively, dete  
  ↳ verifier: CONFIRMED, major. Correct the location to RiemannHypothesis.lean:513-523. Add two paper sites the finder missed: index.html:845 and :868 repeat the same repudiated 'genuine because obtain' argument in
- **riemann-C-004** [major, conf 97, L2] `Papers/riemann/index.html:1321 (References, ref-berry_keating_1999a); PhysProof/Targets/Ri` · **confirmed** / already_handled / fix_ok  
  "Berry, M. V., & Keating, J. P. (1999). H = xp and the Riemann zeros. Nonlinearity, 12(2), 295–301. doi:10.1088/0951-7715/12/2/009"  
  ↳ fix: Regenerate index.html from refs.bib (or hand-edit :1321) to the @incollection form; replace 'Nonlinearity 12 (1999)' with 'in Supersymmetry and Trace   
  ↳ verifier: CONFIRMED, major, and I would RAISE it: META/papers-accuracy-audit-2026-07-26.md RH-01 states 'all 4 Lean docstrings and both paper surfaces fixed', which is false for index.html:1321 and for the jour
- **riemann-C-005** [major, conf 99, L1] `Papers/riemann/index.html:174,184,190,379,383,437,439,445,461,472,477,485,487,493,503,509,` · **confirmed** / already_handled / fix_ok  
  e.g. "berry_keating_operator_existence_axiom, declared inline at PhysProof/Targets/RiemannHypothesis.lean:365 and registered ... at PhysProof/Axioms/M  
  ↳ fix: Either print the pinned commit hash (build.sh already records git rev-parse HEAD per :220) next to every line anchor, or drop line numbers in favour o  
  ↳ verifier: CONFIRMED, major. This is RH-02 from META/papers-accuracy-audit-2026-07-26.md ('systematic Lean line-reference drift, +6 to +251 lines') — already_handled as a FILED finding whose recommended structur
- **riemann-C-006** [major, conf 98, L1] `Papers/riemann/index.html:472, :477 (§3 step 6), :714, :732 (§6.5); refs.bib:301 (loeffler` · **confirmed** / novel / fix_ok  
  "live at Mathlib.NumberTheory.LSeries.{HurwitzZeta,RiemannZeta,ZetaEquiv,Nonvanishing,Convergence}"  
  ↳ fix: Replace ZetaEquiv with the real modules (RiemannZeta for riemannZeta_one_sub; ZetaZeros for isDiscrete_riemannZetaZeros; Nonvanishing for riemannZeta_  
  ↳ verifier: CONFIRMED, major. Fix is correct (riemannZeta_one_sub lives in RiemannZeta.lean; riemannZeta_ne_zero_of_one_le_re is at Nonvanishing.lean:410 — I verified that line). Autonomy L1 is right for the modu
- **riemann-C-007** [major, conf 95, L2] `Papers/riemann/index.html:178, :383, :400, :401, :501 ('BLOCKED (3 blockers)', 'gap ... cu` · **confirmed** / novel / fix_needs_change  
  "the audit returns BLOCKED (3 blockers) — the three named blockers being residue_theorem, riemann_zeta_specialization, and berry_keating_spectral_brid  
  ↳ fix: Paper: update to the live verdict and name the resolved blocker as resolved (under-claim). Project (outside paper, L2): update docs/pillar-criteria.js  
  ↳ verifier: CONFIRMED, major. The PAPER half of the fix is correct and is an under-claim correction (the paper reports more blockage than exists). The PROJECT half needs a change: editing docs/pillar-criteria.jso
- **riemann-C-011** [major, conf 93, L2] `Papers/riemann/index.html:640, :644 (§6.2)` · **confirmed** / novel / fix_ok  
  "define ∫^(n) f dE as a step function …, verify that the sequence is Cauchy in the operator norm topology …, and take the limit"; "Mathlib's C*-algebr  
  ↳ fix: Replace the two paragraphs with the actual construction (weak/sesquilinear definition via stepApprox_convergence → continuousLinearMapOfBilin; no CFC   
  ↳ verifier: CONFIRMED, major. Fix is correct. Add one point: the file also ships `integralBoundedContinuous` (PVMIntegration.lean:3858) as the axiom-free continuous-f route with `integralBoundedContinuous_eq_inte
- **riemann-C-012** [major, conf 92, L2] `Papers/riemann/index.html:461 (§3 step 4: 'axiom-discharged (the unconditional companion)'` · **confirmed** / novel / fix_ok  
  "Classifier verdict: specified (conditional form) / axiom-discharged (the unconditional companion)" vs "The first tactic is by_cases, so the classifie  
  ↳ fix: Make §3 and §6.3 agree; describe stones_theorem_unconditional as 'classifier genuine (case split), mathematically axiom-discharged on every Nontrivial  
  ↳ verifier: CONFIRMED, major. Fix is correct and importantly does NOT propose changing the Lean or the classifier output — it proposes describing both honestly, which is the right call. Autonomy: paper half L2; t
- **riemann-C-013** [major, conf 93, L2] `Papers/riemann/index.html:431 ('spectrum_real … the one fact Step 10 cannot proceed withou` · **confirmed** / novel / fix_ok  
  "proves the load-bearing fact σ(T) ⊂ ℝ … (the spectrum_real theorem, the one fact Step 10 cannot proceed without)"; "The spectral bridge is the formal  
  ↳ fix: State plainly that spectralBridge/riemannHypothesis_conditional carry no spectral content (hrec ⟺ conclusion; _bk unused) and that spectrum_real is no  
  ↳ verifier: CONFIRMED, major. Fix is correct and does not weaken anything. One caution against over-correction: the finder's phrasing 'spectrum_real is not a dependency of Step 10' is right for the PROOF but the 
- **riemann-C-015** [major, conf 97, L2] `Papers/riemann/index.html:563 (§5 'The static figure is pinned to a single commit'), :585` · **confirmed** / novel / fix_ok  
  "The build script for the paper (Papers/riemann/build.sh) records the git rev-parse HEAD at PDF-compile time and embeds it as a metadata stamp in the   
  ↳ fix: Either implement the stamp (build.sh: `git rev-parse HEAD` → SVG <metadata> and a printed hash in the header/§10) or delete the two sentences and prin  
  ↳ verifier: CONFIRMED, major. Fix is correct; the 'either implement or delete' framing is right and the delete branch is the honest minimum. This is the load-bearing dependency of C-005: every stale line number i
- **riemann-C-017** [major, conf 97, L2] `Papers/riemann/index.html:763 (§6.6), echoed :891, :866` · **confirmed** / novel / fix_ok  
  "the critical-line decomposition is the conjunct stronger than RH proper …: it asserts not merely Re(z) = 1/2 (which would follow from zerosAreEigenva  
  ↳ fix: Replace with: 'the decomposition clause is equivalent to Re(z)=1/2, i.e. it IS the Riemann Hypothesis; the axiom therefore asserts RH conjoined with b  
  ↳ verifier: CONFIRMED, major. This is the finding with the cleanest kernel evidence in the unit. Fix is correct and is a strengthening, not a weakening. Autonomy: L2 as filed is defensible for paper prose, but th
- **riemann-C-018** [major, conf 95, L2] `Papers/riemann/index.html:835-842 (§6.8 'The headline theorem. The conditional RH capstone` · **confirmed** / novel / fix_ok  
  "The conditional RH capstone at RiemannHypothesis.lean:427: theorem berryKeatingConjecture_unconditional : ∃ (H : Type) …, Nonempty (BerryKeatingOpera  
  ↳ fix: Print riemannHypothesis_conditional as the 'conditional RH' theorem (and say its hypothesis hrec is RH restated, per riemann-C-013); describe berryKea  
  ↳ verifier: CONFIRMED, major. Fix is correct on all three points ('precisely' -> 'contains' is the right minimal repair). Cross-reference: the repair must be consistent with C-002 (the bare-existence statement is
- **riemann-C-021** [major, conf 85, L2] `Papers/riemann/index.html:170, :886, :933, :972, :1374 (ref wightman_1959 'Earliest writte` · **confirmed** / already_handled / fix_needs_change  
  "Hilbert and Pólya's oral conjecture of 1914 … (reported retrospectively in Wightman 1959 [Wightman 1959] and standardised by Edwards 1974)"; "Wightma  
  ↳ fix: Cite Pólya's 1982 letter to Odlyzko (reproduced on Odlyzko's page) for the origin and Montgomery 1973 as the earliest published mention; drop the Wigh  
  ↳ verifier: CONFIRMED, major. already_handled: META/papers-accuracy-audit-2026-07-26.md lists RH-04 ('Hilbert-Polya "1914" has no publication behind it') as an unrepaired pre-publication item, so this is a filed-
- **riemann-C-022** [major, conf 97, L1] `Papers/riemann/index.html:1012 (§9 density)` · **confirmed** / novel / fix_ok  
  "N(10^13) ≈ 1.97 × 10^13 (Gourdon), in agreement with the von Mangoldt prediction"  
  ↳ fix: Either 'N(2.446 × 10^12) = 10^13' or 'N(10^13) ≈ 4.31 × 10^13'; state which and recompute.  
  ↳ verifier: CONFIRMED, major. Fix is correct; of the two options offered, 'N(2.446 x 10^12) = 10^13' is the one that matches what Gourdon actually computed and keeps :1012 consistent with :992. Autonomy L1 correc
- **riemann-C-023** [major, conf 94, L2] `Papers/riemann/index.html:1006 ('the MontgomeryPairCorrelationHolds.placeholder carrier is` · **confirmed** / novel / fix_ok  
  "the MontgomeryPairCorrelationHolds.placeholder carrier is empirically anchored against Odlyzko's numerical work via the Validation/ scaffold describe  
  ↳ fix: Delete the :1006 sentence or rewrite as 'would be anchored once Validation/RiemannNumericalZerosTest.lean lands'; rewrite C5 to say the Riemann pillar  
  ↳ verifier: CONFIRMED, major. Fix is correct and is the honest direction (it removes an empirical-coupling claim the tree does not support). Note for whoever lands it: the honest §9 already says the right thing t
- **riemann-C-025** [major, conf 93, L2] `Papers/riemann/index.html:1314 ('David Loeffler and Greg Stoll, whose 2025 Mathlib contrib` · **confirmed** / novel / fix_ok  
  "the analytic foundation laid by David Loeffler and Greg Stoll, whose 2025 Mathlib contribution formalised the Hurwitz zeta function …"  
  ↳ fix: Cite Loeffler (2024, Mathlib #12897/#13273) for Hurwitz/Riemann zeta and Stoll, M. (2024, #19043) for nonvanishing; fix both name forms; verify or dro  
  ↳ verifier: CONFIRMED, major. Fix is correct. Naming a real person incorrectly twice in a live paper is the sharpest half — treat the given-name repair as the priority. Surfaces: Papers/riemann/index.html + the D
- **riemann-C-033** [major, conf 97, L2] `PhysProof/Targets/RiemannHypothesis.lean:20 (dashboard `links:` block: 'Loeffler & Stoll, ` · **confirmed** / novel / fix_ok  
  "Loeffler & Stoll, Formalizing the Riemann zeta function (2025) | https://arxiv.org/abs/2501.04348"  
  ↳ fix: Remove the arXiv link or replace it with the Mathlib PRs (#12897, #13273, #19043) / mathlib4_docs pages; regenerate the dashboard node links.  
  ↳ verifier: CONFIRMED, major. Fix is correct: remove the link or point at the real PRs, which I verified — #12897 (Loeffler, 2024-05-27, HurwitzZeta), #13273 (Loeffler, 2024-05-31, RiemannZeta), #19043 (Michael S

### riemann__literature — 29 findings (3 critical, 9 major, 13 minor, 4 enhancement) · verified

- **riemann-L-01** [critical, conf 88, L2] `Papers/riemann/refs.bib (wightman_1959 note); drafts/01-introduction.tex:21-23; drafts/07-` · **confirmed** / partially / fix_ok  
  refs.bib: 'Earliest written record of the Hilbert--Pólya conjecture; transcribed from oral tradition.' Text: 'Hilbert and Pólya's oral conjecture of 1  
  ↳ fix: Replace every 'reported in Wightman 1959 / standardised by Edwards 1974' with: 'suggested orally by Pólya to Landau c. 1912–14 (Pólya, letter to Odlyz  
  ↳ verifier: Sites: refs.bib:170 (note), drafts/01-introduction.tex:21-23, drafts/07-gaps.tex:93-95, drafts/08-bk-axiom.tex:26-28, index.html:170, 886, 933, 972, 1374. Fix as proposed, PLUS: (1) add index.html:886
- **riemann-L-13** [critical, conf 97, L1] `Papers/riemann/refs.bib (newman_1980, doi field); index.html reference list entry ref-newm` · **confirmed** / novel / fix_needs_change  
  newman_1980: 'Simple analytic proof of the prime number theorem', Amer. Math. Monthly 87(9) 693–696, doi 10.1080/00029890.1980.11995128  
  ↳ fix: Set doi = {10.2307/2321853} (JSTOR) for newman_1980; regenerate index.html reference list.  
  ↳ verifier: Severity critical confirmed. FIX CHANGE: set doi = {10.1080/00029890.1980.11995126}, NOT the finder's 10.2307/2321853 -- the former is Crossref-verified against title, author and pages; the latter has
- **riemann-L-14** [critical, conf 97, L1] `Papers/riemann/refs.bib (hellinger_toeplitz_1910, doi field); index.html ref-hellinger_toe` · **confirmed** / novel / fix_ok  
  hellinger_toeplitz_1910: Math. Ann. 69, 289–330, doi 10.1007/BF01456825  
  ↳ fix: doi = {10.1007/BF01456325}.  
  ↳ verifier: Fix exactly as proposed: doi = {10.1007/BF01456325}. Severity critical confirmed. Two sites: refs.bib:344 and index.html:1336. Autonomy L2. Confined to Papers/riemann (grep for BF01456825 across Paper
- **riemann-L-02** [major, conf 95, L2] `drafts/09-empirical.tex:228-230; index.html:1012` · **confirmed** / novel / fix_needs_change  
  '$N(10^{13}) \approx 1.97 \times 10^{13}$ (Gourdon 2004), in agreement with the von Mangoldt prediction'  
  ↳ fix: Replace with a statement Gourdon actually supports, e.g. 'the 10^13-th zero lies at height ≈2.4462×10^12, where N(T) agrees with the Riemann–von Mango  
  ↳ verifier: Add drafts/11-limits.tex:82-83 and index.html:1203 to the site list. FIX CHANGE: do not print 'the 10^13-th zero lies at height ~2.4462x10^12' as if quoting Gourdon -- I searched his paper and he does
- **riemann-L-03** [major, conf 90, L2] `drafts/08-bk-axiom.tex:59-61, 167-169; drafts/06-stack.tex:622-623, 706-707; index.html:73` · **confirmed** / novel / fix_ok  
  Sierra and Townsend 2008: 'the Hamiltonian H=(xp+px)/2 with modified boundary conditions'; 'refined the regulator to a smooth quantum-mechanical confi  
  ↳ fix: Describe Sierra–Townsend 2008 as 'a Landau-level realisation of Connes's absorption-spectrum regularisation of xp'. If the 'smooth confining potential  
  ↳ verifier: Fix as proposed. Two additions. (1) Autonomy L2 (verified: no Lean docstring cites Sierra-Townsend). (2) 06-stack.tex:704-707 / index.html:956 attribute path (a) 'with Sierra-Townsend smoothing' TO th
- **riemann-L-04** [major, conf 88, L2] `drafts/08-bk-axiom.tex:61-63; drafts/06-stack.tex:623-626; index.html:738, 937` · **confirmed** / novel / fix_ok  
  Bender–Brody–Müller 2017: 'a PT-symmetric variant on a complex contour'; 'pursued a PT-symmetric non-Hermitian variant with similarly suggestive spect  
  ↳ fix: Rewrite: 'Bender, Brody and Müller 2017 proposed a non-Hermitian operator with classical limit 2xp whose formal eigenvalues, under a boundary conditio  
  ↳ verifier: Severity: major -> minor. Fix text as proposed; autonomy L2. Note the direction of the error for the record: the paper UNDER-states what Bender-Brody-Muller claim ('suggestive statistics' for an asser
- **riemann-L-05** [major, conf 93, L2] `drafts/09-empirical.tex:56-58, 99-102; drafts/02-contributions.tex:143-145; drafts/11-limi` · **confirmed** / novel / fix_ok  
  'rigorous interval-arithmetic verification on the first 10^{11} in Platt 2010'; 'The modern numerical horizon, supplemented by rigorous interval arith  
  ↳ fix: Add platt_trudgian_2021 to refs.bib; rewrite the horizon sentence: 'rigorously verified to height 3·10^12 (≈1.2×10^13 zeros) by Platt & Trudgian 2021,  
  ↳ verifier: Fix as proposed; autonomy L2. Interacts with L-18 (the platt_2010 entry's year is also wrong) -- apply both in one edit: platt_trudgian_2021 added as the operative rigorous bound, platt_2011 retained 
- **riemann-L-09** [major, conf 92, L2] `Papers/riemann/refs.bib (mathlib_cauchy_integral note); drafts/10.5-mathlib-campaign.tex:3` · **confirmed** / novel / fix_needs_change  
  'Cauchy's integral formula ... merged ≈ April 2024 (PR #10000)'; 'Cauchy's integral formula has been present since approximately April 2024'  
  ↳ fix: 'Cauchy's integral formula has been in Mathlib since January 2022 (mathlib3 PR #10000, Y. Kudryashov; ported to Mathlib 4 in 2023)'. Fix bib note and   
  ↳ verifier: Fix substance correct, one clause unverified: I could not date the Mathlib-4 port, so do NOT print 'ported to Mathlib 4 in 2023' as a fact. Use: 'Cauchy's integral formula has been in Mathlib since Ja
- **riemann-L-15** [major, conf 93, L2] `drafts/06-stack.tex:406-416, 426, 456-461, 497-499; index.html:687, 695` · **confirmed** / novel / fix_ok  
  'Mathlib4 ships the prime number theorem in the Mathlib.NumberTheory.LSeries.PrimeCounting module, derived from ... Nonvanishing ... upstreamed in 202  
  ↳ fix: Rewrite the paragraph: Mathlib (v4.30) has Chebyshev bounds, ζ(1+it)≠0 (Nonvanishing) and Dirichlet's theorem, but NOT the asymptotic π(x)∼x/log x; th  
  ↳ verifier: Fix as proposed; autonomy L2. Sites confirmed: drafts/06-stack.tex:405-416, 419-428, 456-461, 490-499; index.html:687, 695. TWO ADDITIONS. (1) refs.bib:301 (the loeffler_stoll_2025 note) also ends '..
- **riemann-L-16** [major, conf 92, L2] `drafts/11-limits.tex:90-93; index.html:1205` · **confirmed** / novel / fix_ok  
  'Bombieri's 2000 statement of the Clay problem reviews the analytic state of the art and notes the physics-inspired Berry–Keating proposal as one of s  
  ↳ fix: 'Bombieri's 2000 statement reviews the analytic state of the art and records the Hilbert–Pólya view and the Montgomery–Odlyzko–Rudnick–Sarnak random-m  
  ↳ verifier: Fix as proposed; autonomy L2. Useful interaction to record in the same edit: this same paragraph of Bombieri IS a citable in-bibliography source for the Hilbert-Polya view, which is what L-01 needs as
- **riemann-L-24** [major, conf 90, L2] `drafts/11-limits.tex:75-85 ('The fraction of nontrivial zeros known to lie exactly on the ` · **confirmed** / novel / fix_needs_change  
  Best unconditional proportion on the critical line is 2/5 (Conrey 1989); Lean's analytic-number-theory frontier is Mathlib + PNT+ + strongpnt.  
  ↳ fix: Revise §11: 'Levinson 1/3 (1974), Conrey 2/5 (1989), 5/12 (Pratt et al. 2020), 2/3 simple-and-on-the-line (Alpöge–Furman 2026, Lean-verified)'; add bo  
  ↳ verifier: Severity major confirmed for the sec.11 half. FOUR fix changes. (1) Alpoge-Furman is a three-week-old unrefereed arXiv preprint. The paper must label it as such and must not present 2/3 as settled lit
- **riemann-L-28** [major, conf 95, L2] `index.html:453, 661; drafts/03-dag.tex:165; drafts/06-stack.tex:306` · **confirmed** / novel / fix_needs_change  
  'spectral_theorem at SpectralTheorem.lean:2626, discharged against the private spectral_theorem_axiom at line 2607. Classifier verdict: axiom-discharg  
  ↳ fix: Re-anchor the spectral-theorem node to `spectral_theoremB` (SpectralUniqueness.lean:1810), verdict genuine, standard axioms only; note the grade chang  
  ↳ verifier: Fix substance right; three changes. (1) AUTONOMY IS L3, not blank: this changes a published classifier verdict (axiom-discharged -> genuine) and a Figure-1 node colour, both governed by the honest-cou

### signed-riesz__core — 19 findings (8 major, 11 minor) · verified

- **signed-riesz-C-001** [major, conf 98, L1] `Papers/theorem-shorts/signed-riesz/index.html lines 100,137,142 (+ draft.tex:52,114; main.` · **confirmed** / novel / fix_ok  
  'Lean anchor: PhysProof/Analysis/Measure/SignedRiesz.lean:1207 · closed session 419, iter-24, commit 624d9eac' and §2 'The Lean declaration as it live  
  ↳ fix: Cite by declaration name + pinned commit permalink (e.g. sourcehut blob at 624d9eac6 → line 1177), or drop line numbers entirely and keep only `signed  
  ↳ verifier: Locations correct. Add two things the fix should name: (a) the deployed bundle dashboard/src/assets/signed-riesz-paper.js is a fifth surface (auto-generated by scripts/bundle-signed-riesz-paper.js; he
- **signed-riesz-C-002** [major, conf 97, L1] `index.html lines 164,172,187,197,208,258,354 — SignedRiesz.lean:82-83, :1132, :159, :1007,` · **confirmed** / novel / fix_ok  
  Every secondary line reference is presented as 'as it lives ... at the closing commit 624d9eac'  
  ↳ fix: Regenerate every line reference from one declared snapshot (recommend the actual drafting HEAD 7bcd7e581 and say so, or re-pin everything to 624d9eac6  
  ↳ verifier: Confirmed as written. One refinement to the fix: the honest pin is 7bcd7e581 (s421, 2026-05-07) for every secondary number AND for the assert_no_sorry guard, but 624d9eac6 for the closing of the theor
- **signed-riesz-C-003** [major, conf 95, L2] `index.html line 100 (dateline+scope), 142, 354, 391 — 'guarded by an assert_no_sorry linte` · **confirmed** / novel / fix_needs_change  
  The theorem is closed sorry-free ... and guarded by an assert_no_sorry linter (at the closing commit 624d9eac)  
  ↳ fix: (a) Attribute the guard to s421 / 7bcd7e581. (b) Rewrite §6: assert_no_sorry guards sorry-freedom; the trio-only axiom set is verified by #print axiom  
  ↳ verifier: Two changes. (1) Half (a) is the same root cause as C-002 (all secondary refs pinned to 7bcd7e581) -- fold it into C-002's single renumber rather than fixing it twice. The distinctive, load-bearing co
- **signed-riesz-C-004** [major, conf 99, L1] `index.html line 111 (abstract) and line 134 (§1): 'MeasureTheory.RealRMK.rieszMeasure'` · **confirmed** / novel / fix_ok  
  Mathlib version 4.30 carries the positive case as MeasureTheory.RealRMK.rieszMeasure in Mathlib.MeasureTheory.Integral.RieszMarkovKakutani.Real  
  ↳ fix: Replace `MeasureTheory.RealRMK.rieszMeasure` with `RealRMK.rieszMeasure` in the abstract and §1 (and draft.tex/main.tex).  
  ↳ verifier: Confirmed. Surfaces to touch (grep-verified): index.html x4 (abstract line 108, Sec.1 line 134, Sec.3 line 197, Sec.5 line 317), dashboard/src/assets/signed-riesz-paper.js x4, draft.tex:34,255,613, ma
- **signed-riesz-C-005** [major, conf 96, L1] `index.html line 411 (References: rudin_1991) and every 'Rudin 1991 §6 / §6.19' cite (lines` · **confirmed** / partially / fix_needs_change  
  Rudin, W. (1991). Functional Analysis (2nd ed.). McGraw-Hill. ISBN 0-07-054236-8. §6 develops signed measures and the Riesz–Markov–Kakutani theorem; §  
  ↳ fix: In index.html + bundle: 'Rudin, W. (1987). Real and Complex Analysis (3rd ed.). McGraw-Hill. ISBN 0-07-054234-1.' and change the cite key/label to Rud  
  ↳ verifier: Fix is right as far as it goes; it must be extended by one item the finder missed. The SAME s738 commit introduced a NEW bibliographic error in the same file: `git show 499d01728 -- .../refs.bib` show
- **signed-riesz-C-006** [major, conf 95, L1] `index.html <title> line 6 ('18-session'); §1 line 145 ('18 iterations across 14 calendar s` · **confirmed** / partially / fix_needs_change  
  eighteen iterations across fourteen calendar sessions (PhysProof sessions 408–419)  
  ↳ fix: Replace all 'fourteen/14' with 'twelve/12' (408–419 inclusive, verified by JOURNAL/session-408..419.md each mentioning SignedRiesz), fix <title> to 'e  
  ↳ verifier: Fix direction correct; its justification is wrong and must be replaced. 'verified by JOURNAL/session-408..419.md each mentioning SignedRiesz' does NOT hold: grep -c SignedRiesz gives 408:5 409:5 410:3
- **signed-riesz-C-008** [major, conf 96, L2] `index.html line 282 (§4 iter-10 'ContinuousMap.posPart and ContinuousMap.negPart') and lin` · **confirmed** / novel / fix_needs_change  
  Upstream consumed: Mathlib's ContinuousMap.posPart, ContinuousMap.negPart  
  ↳ fix: §4 iter-10: 'in-house `posPart`/`negPart` on C(K, ℝ) (`SignedRiesz.lean:493,497`), built on Mathlib's `Lattice C(K, ℝ)` from `Topology.ContinuousMap.O  
  ↳ verifier: Confirmed, but the fix over-reaches on one clause. Mathlib DOES have Mathlib/Topology/ContinuousMap/Lattice.lean, so the paper's separate references to `Topology.ContinuousMap.Lattice` (Sec.4 iter-9, 
- **signed-riesz-C-009** [major, conf 90, L2] `index.html lines 175 (§2 'Pseudo-metrizability is the standard textbook precondition for t` · **confirmed** / novel / fix_needs_change  
  The hypothesis is the textbook hypothesis ... Folland [§7.3] uses metrizability ... There is no level of abstraction at which the proof typechecks whi  
  ↳ fix: Rewrite §2/§6: 'Textbooks obtain uniqueness by restricting to regular measures on any compact Hausdorff K; we instead assume pseudo-metrizability, und  
  ↳ verifier: Severity major and the Sec.2/Sec.6 rewrite are right. Three changes to the fix. (1) The proposed companion `signed_riesz_representation_regular` is a new Lean statement = L3; file it as a proposal, do

### signed-riesz__literature — 13 findings (5 major, 6 minor, 2 enhancement) · verified

- **signed-riesz-L-001** [major, conf 97, L1] `Papers/theorem-shorts/signed-riesz/refs.bib entry rudin_1991 (edition/year/ISBN fields)` · **confirmed** / partially / fix_ok  
  @book{rudin_1991, title={Real and Complex Analysis}, edition={2nd}, publisher={McGraw-Hill}, year={1987}, isbn={0-07-054234-1}}  
  ↳ fix: In refs.bib set rudin_1991 edition={3rd}; keep year 1987 / ISBN 0-07-054234-1; optionally rename key to rudin_1987 (4 cite sites in draft.tex) since t  
  ↳ verifier: Unchanged in substance; two refinements to the fix. (1) Prefer NOT renaming the key: rudin_1991 -> rudin_1987 would touch 4 \cite sites in draft.tex plus 4 '#ref-rudin_1991' anchors, 4 'Rudin 1991' vi
- **signed-riesz-L-002** [major, conf 98, L1] `Papers/theorem-shorts/signed-riesz/refs.bib entry folland_1999 (edition field)` · **confirmed** / novel / fix_ok  
  @book{folland_1999, title={Real Analysis: Modern Techniques and Their Applications}, edition={3rd}, publisher={Wiley-Interscience}, year={1999}, isbn=  
  ↳ fix: refs.bib folland_1999: edition={2nd}.  
  ↳ verifier: Confirmed as written. Severity 'major' is defensible but I would call it moderate-major: the defect is confined to refs.bib and the PDF is not built/served (Papers/README.md:47 records the short as 'n
- **signed-riesz-L-003** [major, conf 96, L2] `Papers/theorem-shorts/signed-riesz/index.html References block (Rudin entry) and dashboard` · **confirmed** / partially / fix_needs_change  
  Rudin, W. (1991). Functional Analysis (2nd ed.). McGraw-Hill. ISBN 0-07-054236-8. §6 develops signed measures and the Riesz–Markov–Kakutani theorem; §  
  ↳ fix: Regenerate index.html's reference list from refs.bib (after L-001/L-002) or hand-edit the Rudin entry to 'Rudin, W. (1987). Real and Complex Analysis   
  ↳ verifier: Confirmed; the fix is incomplete on one point. Beyond the References entry, index.html carries 4 '#ref-rudin_1991' cite anchors whose visible label reads 'Rudin 1991' (4 occurrences) at lines 132/175/
- **signed-riesz-L-010** [major, conf 95, L2] `Papers/theorem-shorts/signed-riesz/draft.tex §1 ('Cybenko's \S III proof routes through si` · **confirmed** / novel / fix_ok  
  Cybenko's §III proof routes through signed Riesz ... using a discriminatory-function lemma [Cybenko 1989] Lemma 1 to force the measure to be zero  
  ↳ fix: Write 'Cybenko's Theorem 1 (§2) routes through signed Riesz ... then Lemma 1 (§2) forces μ = 0' and correct the bib note to 'Theorem 1 (§2) invokes Ha  
  ↳ verifier: Confirmed as written. Two refinements. (1) Partial defence worth recording so the correction is not itself an over-correction: '§III' read as §3 is not baseless, since §3's Theorem 2 is proved by comb
- **signed-riesz-L-011** [major, conf 88, L2] `Papers/theorem-shorts/signed-riesz/draft.tex §5 'Downstream unblocked' item 2 ('The ReLU d` · **confirmed** / novel / fix_needs_change  
  The ReLU discriminatory property: ∫ relu(w·x+b) dμ = 0 for all w,b implies μ = 0. Cybenko 1989 Lemma 1, direct because ReLU is non-zero on a half-spac  
  ↳ fix: Say 'the ReLU analogue of Cybenko's Lemma 1 (Cybenko proves it for bounded sigmoidals; ReLU is covered by Leshno–Lin–Pinkus–Schocken 1993, Theorem 1)'  
  ↳ verifier: Confirmed, but the proposed replacement wording would introduce a second misattribution and must be changed. Leshno-Lin-Pinkus-Schocken 1993 proves the UAT for locally-bounded non-polynomial activatio

### modules-and-ledgers__core — 29 findings (13 major, 16 minor) · verified

- **ML-001** [major, conf 90, L1] `.papers-render-audit.json (generated 2026-08-31T02:46:20Z); consumed by scripts/papers-cov` · **partially** / novel / fix_needs_change  
  summary: pass 236 / fail 4 / render_fail 4 — files flagged katex_errors: PhysProof/Algebra/LieGroup/CompactSimple.lean (3× \begin{psmallmatrix}), SOCo  
  ↳ fix: Re-run `make papers-render-check` (node tests/papers-render-audit.js) after the s895 pages are deployed to KV, commit the refreshed .papers-render-aud  
  ↳ verifier: Two defects, not one. (1) STALE REPORT (minor, L1): .papers-render-audit.json's four katex_errors rows are pre-fix artifacts of a run that straddled commit 98f1f7ed2; papers-coverage-audit.py merges t
- **ML-002** [major, conf 97, L1] `.papers-db entries for PhysProof/Validation/CosmologyGravity/BlackHoleShadowTest.lean and ` · **confirmed** / partially / fix_needs_change  
  Papers/README.md: module pages 'are auto-generated from the source tree by scripts/export-papers-html.py' and 'regenerated on each session end'. The D  
  ↳ fix: Patch the two .papers-db `paper` strings to the corrected text (or force-regenerate exactly those two nodes) so DB == disk, then add an exporter self-  
  ↳ verifier: Same defect, one degree worse than stated. The finding frames the risk as prospective ('a plain re-export would silently re-publish a wrong constant band'). It is not prospective: scripts/deploy-dashb
- **ML-003** [major, conf 95, L2] `Papers/modules/PhysProof_Physics_QFT_Constructive_RenormalizationGroup.html (published mod` · **confirmed** / novel / fix_needs_change  
  "The two registered theorems in the file — asymptotic_freedom_SUN and uv_stability — are both proved without sorry, giving a closed formal foundation   
  ↳ fix: Regenerate the RenormalizationGroup node (`make papers` will do so: input_hash no longer matches) and re-export; until then add a stale banner. Longer  
  ↳ verifier: Claim and evidence stand as written. Two corrections to the fix. (1) The flag is `--file PATH`, not a bare `make papers`: `python3 scripts/generate-papers.py --file PhysProof/Physics/QFT/Constructive/
- **ML-004** [major, conf 95, L2] `Papers/modules/PhysProof_Foundations_QuantumDarwinism_SpectrumBroadcast.html` · **confirmed** / novel / fix_ok  
  "In PhysProof the theorem strong_qd_implies_approx_sbs proves, sorry-free, the existence of a positive constant C with C ≤ √ε + √δ — establishing that  
  ↳ fix: Regenerate the SpectrumBroadcast node and re-export; and add to export-papers-html.py a cheap cross-check that flags any page sentence pairing 'theore  
  ↳ verifier: Stands as written; severity major is right, arguably the worst of the set since the page's sentence is not merely stale but describes a retired honesty defect as a result. One addition to the fix: the
- **ML-006** [major, conf 97, L2] `README.md:152-163 (root README, '## Published papers')` · **confirmed** / partially / fix_ok  
  "Six papers are published and served from the dashboard (… header → "Interesting Papers")" followed by a 6-row table (awareness, in-verse, validation-  
  ↳ fix: Replace the hand-written table with the 13/14-row list (or generate it from scripts/paper-manifests.py's PAPERS registry + the pillar/short routes) an  
  ↳ verifier: Stands. Two additions. (1) The same undercount appears on two more surfaces that must move in one pass: docs/PITCHES.md:112 ('seven published papers', ML-008) and CLAUDE.md:188 ('The eleven companion 
- **ML-007** [major, conf 95, L3] `README.md:136` · **confirmed** / partially / fix_needs_change  
  "The paper introduces a four-condition property AWARENESS (small caps, technical sense, strictly weaker than phenomenal consciousness)"  
  ↳ fix: Rewrite to the V4.0+ wording used in CLAUDE.md/STRATEGY.md: 'entailing no phenomenal property and claiming no rank on a consciousness scale'.  
  ↳ verifier: Claim confirmed; the LOCATION is incomplete and the fix inherits the gap. `grep -rn 'strictly weaker'` over the repo shows the retired phrasing survives at TWO places in README.md, not one: line 5 (th
- **ML-011** [major, conf 98, L2] `Papers/README.md (Standalone list + Status ledger table)` · **confirmed** / partially / fix_ok  
  "the table at the bottom of this section is the authoritative ledger" — 16 rows, none for einselection-coarse-grained.  
  ↳ fix: Add the standalone bullet and the ledger row: einselection-coarse-grained | V1.0 | 2026-08-21 | Foundations/QuantumDarwinism/{Einselection,Redundancy,  
  ↳ verifier: Stands, and the fix's last clause ('also update the s738 footnote') is more load-bearing than it reads -- that footnote is itself wrong in two more places, and an executor should sweep all three at on
- **ML-018** [major, conf 97, L2] `dashboard/src/html/client-app.js:6104-6122 (Interesting Papers dropdown data)` · **confirmed** / novel / fix_ok  
  date cells: awareness 'April 2026 · V4.0'; in-verse 'April 2026 · V1.3'; chiang-reply 'June 2026 · V1.3'; cyclic-universe 'June 2026 · V2'; compressio  
  ↳ fix: Correct the eight cells (or derive label/date from a single registry — scripts/paper-manifests.py already knows every slug; add version+date there and  
  ↳ verifier: Confirmed with one counting correction and one addition. COUNTING: PP_PAPERS at client-app.js:6104-6122 holds 12 entries, not 13; the thirteenth date cell ('May 2026 · V1' for yang-mills) is in PP_PIL
- **ML-019** [major, conf 95, L2] `dashboard/src/lib/site-registry.js:57-101` · **confirmed** / novel / fix_needs_change  
  date: 'April 2026 · V4.0' (awareness), 'April 2026 · V1.3' (in-verse), 'June 2026 · V1.3' (chiang-reply), 'June 2026 · V1.0' (compression-intelligence  
  ↳ fix: Fix alongside ML-018 from one source; add a cross-surface lint (`make lint-surfaces` family) that greps each served index.html banner and compares to   
  ↳ verifier: Confirmed but UNDERCOUNTED: site-registry.js carries EIGHT stale cells, not six. The finder's own evidence line lists six served versions and silently drops two entries that are also wrong: line ~73 c
- **ML-023** [major, conf 97, L2] `Papers/modules/PhysProof_Foundations_InformationThermodynamics_ThermoTriangle.html` · **confirmed** / novel / fix_needs_change  
  "…falls strictly below the bound — the \"sub-Landauer\" regime in which the bound is approached but not saturated (landauer_berut_sub_saturation, prov  
  ↳ fix: Regenerate the ThermoTriangle node now (do not wait for a full `make papers`): `python3 scripts/generate-papers.py --only PhysProof/Foundations/Inform  
  ↳ verifier: Claim and evidence stand; the fix's mechanics are wrong in one detail and incomplete in another. (1) scripts/generate-papers.py has no `--only` flag; the single-file flag is `--file PATH` (usage block
- **ML-024** [major, conf 97, L2] `Papers/modules/PhysProof_Validation_LandauerTest.html` · **confirmed** / novel / fix_needs_change  
  "(landauer_long_chain_jun_brackets_limit_berut_undersaturates) The Jun 1σ band brackets the Landauer limit while the Bérut 1σ band lies entirely below  
  ↳ fix: Regenerate the LandauerTest node and re-export (same mechanism as ML-023).  
  ↳ verifier: Stands. Same two mechanical corrections as ML-023: the flag is `--file PATH` not `--only`, and re-export must be followed by `make deploy` because production KV is fed from .papers-db rather than from
- **ML-025** [major, conf 97, L2] `Papers/modules/PhysProof_Validation_CrossValidation.html` · **confirmed** / novel / fix_needs_change  
  "The theorem glueball_spectrum_resolved conjoins glueball_0pp_2pp_disjoint and glueball_2pp_0mp_disjoint." … "(iv) the glueball states 0++, 2++, 0−+ a  
  ↳ fix: Regenerate the CrossValidation node and re-export; add the 'page predates source' banner mechanism.  
  ↳ verifier: Confirmed, and there is a SECOND defect at the same place that the finding misses and that the proposed fix would silently reproduce. PhysProof/Validation/CrossValidation.lean:32 -- the module's own '
- **ML-029** [major, conf 90, L2] `Papers/modules/*.html (235 pages) vs PhysProof/**/*.lean at HEAD` · **partially** / novel / fix_ok  
  Papers/README.md: the pages 'provide citation-stable URLs for each formalized object' and are 'auto-generated from the source tree'.  
  ↳ fix: (1) Regenerate the 7+4 named nodes immediately (targeted, not the $150 full run). (2) Make staleness visible: exporter stamps each page with generated  
  ↳ verifier: Headline numbers survive with the buckets re-sorted. Cache-stale 235/235 and source-changed 235/235: CONFIRMED exactly. Statement-level drift: 8 pages assert something retired or false (the finder's 7


## Source (critical + major)

### U00__audit — 12 findings (1 major, 6 minor, 5 enhancement) · verifier pending

- **U00__audit-001** [major, conf 95, L2] `PhysProof/Linter.lean:263-286 (checkBarePropField) / :308 (barePropField)`  
  The build-gated `barePropField` linter has been unable to fire on ANY structure field since the session-253 'tightening' (commit be37adc58). It whnf's  
  ↳ fix: Replace the raw-type check with: `let some (.inductInfo ind) := env.find? declName | return none` then `forallBoundedTelescope fieldInfo.type (some (i

### U01__audit — 29 findings (3 major, 19 minor, 7 enhancement) · verifier pending

- **U01__audit-001** [major, conf 95, L2] `PhysProof/Algebra/LieGroup/MatrixLieGroup.lean:1330 SpecialUnitaryGroup.killingForm_negati`  
  .sorry-db labels the MatrixLieGroup theorem `killingForm_negative_definite` proof_kind=axiom_discharged, but the proof is a genuine pure-kernel argume  
  ↳ fix: Key the classifier's axiom_discharged/specified/vacuous sets by (file, name) or by fully-qualified name (the report already carries `file`); re-run `m
- **U01__audit-005** [major, conf 95, L3] `PhysProof/Algebra/LieGroup/Representations.lean:293 LieGroupRep.IsIrreducible`  
  The nontriviality guard `V ≠ PUnit →` is a type-level inequality that does not exclude zero-dimensional representation spaces: the zero representation  
  ↳ fix: L3 statement change: `def IsIrreducible ρ : Prop := Nontrivial V ∧ ∀ W : Submodule ℂ V, (∀ g, ∀ w ∈ W, ρ.ρ g w ∈ W) → W = ⊥ ∨ W = ⊤`. Adjust `schurs_l
- **U01__audit-006** [major, conf 92, L3] `PhysProof/Algebra/LieGroup/CompactSimple.lean:873 lieDim (and :850 compact_simple_classifi`  
  `lieDim G` is kernel-provably the SAME natural number for every compact simple group: `lieDim SU(2) = lieDim SU(3) = lieDim E₈ = lieDim G₂` all close   
  ↳ fix: L3. Minimal honest step (~150 LOC): add a field `lieDim : ℕ` (or `lieAlgDim`) to `CompactSimpleLieGroup` — or a separate class `HasLieDim G` — with in

### U02__audit — 13 findings (2 major, 5 minor, 6 enhancement) · verifier pending

- **U02__audit-001** [major, conf 95, L3] `PhysProof/Algebra/LieGroup/SpecialOrthogonalGroup.lean:2151 SpecialOrthogonalGroup.SU2_dou`  
  Six live, sorry-free, pure-kernel theorems of this file — including the headline SU(2)→SO(3) double cover — are classified proof_kind='stale', provena  
  ↳ fix: Re-point the six records' file/line to SpecialOrthogonalGroup.lean (the guard block at :2255 is 'auto-generated from .sorry-db' and already names them
- **U02__audit-002** [major, conf 90, L3] `PhysProof/Targets/ConstructiveProofChain.lean:443-457 bakryEmeryStep (narrates PhysProof.b`  
  bakryEmeryStep records status := .proved, modulePath 'Algebra.LieGroup.MatrixLieGroup', keyResult 'bakryEmeryCurvature_SUN', output 'Ric(SU(N)) = N/4,  
  ↳ fix: modulePath := "Algebra.LieGroup.SpecialOrthogonalGroup"; status := .partiallyDone (or a new 'definition-only' tag), output/physicsContent reworded to 

### U03__audit — 22 findings (1 critical, 3 major, 14 minor, 4 enhancement) · verifier pending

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

### U04__audit — 11 findings (1 major, 5 minor, 5 enhancement) · verifier pending

- **U04__audit-001** [major, conf 97, L1] `PhysProof/Analysis/Hermitian/CourantFischerMinMax.lean:1490-1522 courant_fischer_min_max; `  
  The file's headline exports only `Module.End.HasEigenvalue T (courantFischerValue T k)` — that the min-max value is SOME eigenvalue — while the actual  
  ↳ fix: Add (L1, no existing statement touched) `courantFischerValue_le_eigenvalue`, `eigenvalue_le_courantFischerValue`, and `courantFischerValue_eq_eigenval

### U05__audit — 15 findings (9 minor, 6 enhancement) · verifier pending


### U06__audit — 14 findings (1 major, 9 minor, 4 enhancement) · verifier pending

- **U06__audit-001** [major, conf 88, L3] `PhysProof/Analysis/SpectralGap/CorrelationDecay.lean:985-1247 exponential_decay_implies_sp`  
  Since s771 (commit 172c7e103: `SpectralMeasure` gained the `represents : PVMRepresentsC T pvm` field, tying `E.pvm` to `Ham` via the clamp calculus) t  
  ↳ fix: (a) L1 now: docstring + header + NARRATIVE disclosure that, since s771, the hypothesis set is inconsistent and the theorem carries no content; retire 

### U07__audit — 11 findings (1 major, 5 minor, 5 enhancement) · verifier pending

- **U07__audit-001** [major, conf 95, L1] `PhysProof/Analysis/SpectralTheory/BoundedTransformLift.lean:56-86 (NARRATIVE 'State (sessi`  
  The module contradicts itself about whether `constructSpectralPVM_domain_scalarMeasure_axiom` is superseded. Seven narrations (header 'State (s755)',   
  ↳ fix: Docstring-only (L1): add a 'State (s771/s775)' entry to the NARRATIVE (converse landed s765, ↔ landed s766, supersession claimed s771 via prop-2026-07

### U08__audit — 17 findings (1 major, 9 minor, 7 enhancement) · verifier pending

- **U08__audit-001** [major, conf 95, L1] `PhysProof/Analysis/SpectralTheory/RMKSpectralConstruction.lean:13 (dashboard `desc:`), Phy`  
  The file header still narrates the s739 state: `desc:` ends 'Remaining: multiplicativity → idempotence, σ-additivity, and the dyadic tie T = ∫ λ dE(λ)  
  ↳ fix: Rewrite `desc:` to the closed state (Stage 1 CLOSED s746: all four BorelPVM fields proved, `spectralBorelPVM` constructed, `boundedBorelPVM_tie` prove

### U09__audit — 14 findings (1 major, 9 minor, 4 enhancement) · verifier pending

- **U09__audit-003** [major, conf 82, L3] `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean:6750-6786 (HasDenseUniformAnalyti`  
  The Stage-4 capstone `exists_global_isometry_of_dense_uniform_analytic` needs `HasDenseUniformAnalyticVectorsAbove T |s|` (density of vectors with an   
  ↳ fix: L1 docstring correction now: replace 'Establishing the predicate for c > 0 is Nelson's heat-operator theorem … the genuinely open content' with an hon

### U10__audit — 15 findings (2 major, 8 minor, 5 enhancement) · verifier pending

- **U10__audit-001** [major, conf 97, L2] `PhysProof/Analysis/UnboundedOperator/DiagonalOperator.lean:389 diagOp_isEssSelfAdjoint; :3`  
  Both theorems are proved by discharging nelson_analytic_vector_ess_self_adjoint_axiom and are the ONLY two carriers of that axiom in the whole reposit  
  ↳ fix: L1/L2: add `theorem diagOp_isEssSelfAdjoint_direct (lam) : (diagOp lam).IsEssSelfAdjoint` and `numberOperator_isEssSelfAdjoint_direct` in DiagonalOper
- **U10__audit-003** [major, conf 90, L3] `PhysProof/Analysis/UnboundedOperator/ClampedIntegral.lean:810 HasMassGap; PhysProof/Analys`  
  HasMassGap has no vacuum conjunct: nothing requires 0 ∈ σ(T) (e.g. E.pvm.proj {0} ≠ 0). Consequently the headline existence theorem hasMassGap_exists   
  ↳ fix: (a) L1 (no statement change): strengthen the WITNESS — restate hasMassGap_exists's docstring honestly (constant operator, no vacuum) and add `hasMassG

### U11__audit — 14 findings (8 minor, 6 enhancement) · verifier pending


### U12__audit — 17 findings (1 critical, 5 major, 8 minor, 3 enhancement) · verifier pending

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

### U13__audit — 11 findings (1 critical, 2 major, 4 minor, 4 enhancement) · verifier pending

- **U13__audit-001** [critical, conf 97, L3] `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean:844 constructSpectralPVM_domain_`  
  The live axiom set is INCONSISTENT: `False` is derivable in the current environment from `constructSpectralPVM_domain_scalarMeasure_axiom` plus the in  
  ↳ fix: (1) Register `constructSpectralPVM_domain_scalarMeasure_axiom` in `.refuted-axioms.json` with refutation_decls [pushforward_secondMoment_set_eq_univ, 
- **U13__audit-002** [major, conf 92, L1] `PhysProof/Analysis/UnboundedOperator/SpectralGeneralCaseAudit.lean:1004-1010 (§14c header)`  
  The section narrates 'PVMRepresentsC DOES pin its PVM' on atomic PVMs and 'non-uniqueness of the representing PVM is EQUIVALENT to the existence of a   
  ↳ fix: Docstring/L1: reword §14 to 'a dyadic twin SUFFICES for non-uniqueness' and §14c/§14e to 'dyadic twins of an atomic PVM coincide, so the twin route to
- **U13__audit-003** [major, conf 95, L1] `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean:88-125 (REFERENCES block) and Ph`  
  Several REFERENCES entries carry DOIs that resolve to unrelated works — a fabrication-axis defect in the module's citation surface. 'Reed & Simon Vol.  
  ↳ fix: L1: delete the mis-resolved DOI lines (keep the Reed & Simon chapter DOI 10.1016/b978-0-12-585001-8.50004-0, which is plausible), or replace with the 

### U14__audit — 12 findings (3 major, 6 minor, 3 enhancement) · verifier pending

- **U14__audit-001** [major, conf 97, L3] `PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean:2031 spectralGenerator_extends; Ph`  
  The six forward-Stone theorems are classified warrant-empty (.warrant-empty-report.json, .sorry-db proof_kind=warrant_empty) ONLY because of the binde  
  ↳ fix: Delete the `hE : E.Represents A hsa` binder from spectralGenerator_extends, spectralGenerator_restriction, stones_theorem_forward and their three _unc
- **U14__audit-002** [major, conf 92, L3] `PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean:3359 stones_theorem_unconditional `  
  stones_theorem_unconditional is recorded as proof_kind `genuine` although for every non-subsingleton H its entire content is `stones_theorem_bijection  
  ↳ fix: Reclassify to axiom-discharged in .sorry-db (or extend detect-axiom-discharge.py to catch `by_cases ...; exact axiom` where one branch is the whole no
- **U14__audit-003** [major, conf 90, L2] `PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean:2966 stones_theorem_bijection_nont`  
  (a) Docstring is stale: it says 'spectralGenerator_extends is a sorry'd dominated-convergence step' and 'stones_theorem_forward takes a hypothesis abo  
  ↳ fix: Rewrite the retirement plan in both places: (1) prove `StronglyContUnitaryGroup.ext_of_generator_eq (h : G₁.generator = G₂.generator) : G₁ = G₂` in St

### U15__audit — 20 findings (7 major, 11 minor, 2 enhancement) · verifier pending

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

### U16__audit — 11 findings (2 major, 7 minor, 2 enhancement) · verifier pending

- **U16__audit-001** [major, conf 96, L3] `PhysProof/Bridge/QuantumInfoBridge.lean:169-178 (structure PhysProof.Bridge.PVMFiniteOutco`  
  PVMFiniteOutcome is neither a PVM nor a POVM. Its four fields (proj / isProjection / orthogonal / complete) demand only that the operators be a family  
  ↳ fix: Add the missing field, preserving (indeed restoring) statement strength: `selfAdjoint : forall i, IsSelfAdjoint (proj i)` (or, matching the in-house c
- **U16__audit-003** [major, conf 92, L3] `PhysProof/Bridge/QuantumInfoBridge.lean:193-210 (structure InformationMassGap), with lines`  
  `InformationMassGap` carries no information-theoretic content whatsoever. Its full data is (gap : R, 0 < gap, decayRate : R, prefactor : R, 0 <= prefa  
  ↳ fix: Two honest options, both preserving strength. (a) Demote the prose: retitle the docstring to say plainly that `InformationMassGap` records the two PAR

### U17__audit — 10 findings (2 major, 6 minor, 2 enhancement) · verifier pending

- **U17__audit-001** [major, conf 92, L1] `PhysProof/CategoryTheory/CechSetCohomology.lean:334-364 (IsTwoCocycle / coboundaryOfOne / `  
  The degree-2 layer is NOT a cochain complex for the nonabelian coefficient group the module actually uses. `coboundaryOfOne g` (line 330) is not in ge  
  ↳ fix: Preserve every statement; add the two missing facts and stop over-reading the predicate. (1) Add `coboundaryOfOne_isTwoCocycle` for `[CommGroup Γ]` (~
- **U17__audit-002** [major, conf 95, L1] `PhysProof/CategoryTheory/CechSetCohomology.lean:113-115 (module header, Honesty notes)`  
  The module header's honesty note deflects the nonabelian degree-2 worry with 'the degree-1 layer, **where the witness lives**, is standard nonabelian   
  ↳ fix: Rewrite the honesty note to: 'the degree-1 layer is standard nonabelian Čech; the degree-2 layer, where the s713 TetrahedronWitness lives, uses a fixe

### U18__audit — 8 findings (2 major, 4 minor, 2 enhancement) · verifier pending

- **U18__audit-001** [major, conf 93, L3] `PhysProof/Combinatorics/MoserSpindle.lean:342 `recorded_bounds_are_not_tight` (docstring 3`  
  `recorded_bounds_are_not_tight : (4 : ℕ) < 5 ∧ (5 : ℕ) < 7 := by decide` is a bare numeral tautology that mentions neither χ(ℝ²), nor the Moser spindl  
  ↳ fix: Replace the numeral tautology with statements that actually carry the gap, as honest sorrys (the WITNESS-DEPTH `_unconditional` convention): `theorem 
- **U18__audit-002** [major, conf 95, L3] `PhysProof/Combinatorics/MoserSpindle.lean:327 `chromatic_number_of_plane_ge_four` (docstri`  
  The file's headline theorem is named `chromatic_number_of_plane_ge_four` and the dashboard header advertises it as 'Together: the chromatic number of   
  ↳ fix: Add the real bound to the file, exactly as the probe proves it, and make it — not the conjunction — the theorem the name `chromatic_number_of_plane_ge

### U19__audit — 17 findings (4 major, 9 minor, 4 enhancement) · verifier pending

- **U19__audit-001** [major, conf 92, L1] `PhysProof/Computable/HydrogenSpectrum.lean:11-15 (@dashboard `relevance`, 'from first prin`  
  The dashboard-visible `relevance` field asserts the file can 'derive the hydrogen ground state energy (-13.6 eV), harmonic oscillator energy levels, a  
  ↳ fix: L1 docstring edit at both sites: replace 'derive ... from first principles' with the true claim -- 'evaluates the closed-form Bohr/oscillator/box spec
- **U19__audit-002** [major, conf 95, L2] `Papers/modules/PhysProof_Computable_HydrogenSpectrum.html (definition of the transition en`  
  The PUBLISHED module paper still carries the sign-inverted transition definition that session 889 fixed in Lean, and the formula it prints is self-con  
  ↳ fix: Regenerate the module paper from the post-s889 source (L2: it is a published artifact under Papers/ and mirrored in .papers-db). The corrected sentenc
- **U19__audit-003** [major, conf 94, L2] `Papers/modules/PhysProof_Computable_HydrogenSpectrum.html (section 'Computed Values and Th`  
  The published paper claims the module's #eval outputs 'reproduce the Rydberg-series lines to six significant figures across the Lyman, Balmer, and Pas  
  ↳ fix: L2 paper regeneration: replace with 'reproduce the Rydberg-series lines to three significant figures; the residual 5.4e-4 is the reduced-mass correcti
- **U19__audit-005** [major, conf 93, L2] `Papers/modules/PhysProof_Computable_HydrogenSpectrum.html, section 'Validation: Computatio`  
  The published paper documents, as content OF THIS MODULE, three `Measurement` records and three consistency theorems that no longer exist anywhere: it  
  ↳ fix: L2 paper regeneration. The replacement section should describe the honest post-s889 architecture: the module computes, `Validation/ParticlePhysics/Hyd

### U20__audit — 32 findings (1 critical, 9 major, 19 minor, 3 enhancement) · verifier pending

- **U20__audit-021** [critical, conf 92, L1] `PhysProof/Foundations/Units.lean:48-52 (header '## Connection to Yang-Mills') and 104-119 `  
  Units.lean's header and NARRATIVE still assert the exact compile-time guarantee that session 739 corrected AWAY in the sibling file. The header ends '  
  ↳ fix: (a) Header line 52 → 'Type-safe units make dimension mismatches non-elaborating; they say nothing about metric signature or sign conventions (see `Fou
- **U20__audit-001** [major, conf 92, L3] `PhysProof/Foundations/ReversibleComputation.lean:299 theorem bennett_reversibility`  
  `bennett_reversibility` is counted as proof_kind="genuine" in `.sorry-db` while its OWN docstring declares it closed by a degenerate constant witness   
  ↳ fix: Add an entry to `.inhabitation-only.json` naming `bennett_reversibility` with the reason quoting its own 2026-08-06 honesty note; the headline count d
- **U20__audit-002** [major, conf 88, L3] `PhysProof/Foundations/ReversibleComputation.lean:336 theorem unitary_is_reversible`  
  'Bridge 7: Unitary operators are reversible (bijective)' takes a `LinearIsometryEquiv` as hypothesis and concludes `Function.Bijective`. A `≃ₗᵢ` IS a   
  ↳ fix: Restate the bridge from the adjoint identity rather than from an equivalence: `theorem unitary_is_reversible (U : H →L[ℂ] H) (h : ContinuousLinearMap.
- **U20__audit-004** [major, conf 96, L1] `PhysProof/Foundations/Convention.lean:96-122 (NARRATIVE block)`  
  The NARRATIVE block still carries the exact signature attribution that session 797 corrected in the REFERENCES block of the SAME file: it says PhysPro  
  ↳ fix: Edit the NARRATIVE sentence to 'following Weinberg's (-,+,+,+) convention rather than the (+,-,-,-) signature used by Peskin & Schroeder', matching th
- **U20__audit-011** [major, conf 88, L1] `PhysProof/Foundations/CellularAutomata.lean:216-222 def CellularAutomaton.IsReversible (do`  
  The `IsReversible` docstring justifies invertibility with a false reason: 'For finite configurations, injective ↔ bijective (by pigeonhole), so revers  
  ↳ fix: Replace the sentence with the honest version: 'For CA global maps on the full shift ℤ → S with S finite, injectivity implies surjectivity — this is He
- **U20__audit-013** [major, conf 97, L1] `PhysProof/Foundations/TrianglePattern.lean:152-157 (@[simp] def commonRole + @[simp] theor`  
  `@[simp] def commonRole : T.Role := T.ρ₁ T.v₁` and `@[simp] theorem rho1_eq_commonRole : T.ρ₁ T.v₁ = T.commonRole := rfl` are mutually inverse rewrite  
  ↳ fix: Drop `@[simp]` from `def commonRole` (line 152) — the unfolding equation is the wrong normal form here, since the whole point of `commonRole` is to be
- **U20__audit-014** [major, conf 90, L3] `PhysProof/Foundations/TrianglePattern.lean:402-409 theorem triangleFamily_sameRole_commonR`  
  The s573 honesty correction replaced a vacuous `∃ σ, True` sorry with a theorem that has no TriangleFamily content of its own: its body is `ht₁.trans   
  ↳ fix: Two options that both preserve strength. (a) Make the unused hypotheses load-bearing by stating the transported, homogeneous version — `theorem triang
- **U20__audit-019** [major, conf 94, L3] `PhysProof/Foundations/PhysicalConstants.lean:200-217 class NaturalUnits / class PlanckUnit`  
  `NaturalUnits` and `PlanckUnits` are classes whose every field is DEFINITIONALLY TRUE, so they are trivially inhabited and can never fail. `PhysConst.  
  ↳ fix: Make the classes discriminating by parameterising the constants rather than hard-setting them: `class UnitSystem where hbarVal cVal GVal : ℝ; hbar_pos
- **U20__audit-024** [major, conf 97, L1] `PhysProof/Foundations/Units.lean:96-99 (REFERENCES) and 106-107 (NARRATIVE), plus the dash`  
  The arXiv:2509.13142 citation is MIS-ATTRIBUTED: the file credits it to 'Novak & Escardio 2023'. The paper at that identifier is 'Formalizing dimensio  
  ↳ fix: Correct both blocks to 'Bobbin, Jones, Velkey & Josephson (2025), "Formalizing dimensional analysis using the Lean theorem prover", arXiv:2509.13142' 
- **U20__audit-026** [major, conf 95, L2] `PhysProof/Foundations/Units.lean:376-500 (structure Quantity and all its operations)`  
  The typed `Quantity` system — the object the s739 hardening was FOR, and the object every 'type-safe units' claim in this unit rests on — has ZERO con  
  ↳ fix: Wire ONE real consumer, which also settles the truth of the dashboard claim. Smallest credible target: give `Validation/Measurement.lean`'s record a `

### U21__audit — 28 findings (2 critical, 8 major, 14 minor, 4 enhancement) · verifier pending

- **U21__audit-018** [critical, conf 97, L3] `PhysProof/Foundations/Probability/BornRuleFromBits.lean:297-311 EnvariancePrinciple`  
  `def EnvariancePrinciple (n : ℕ) (amplitudes : Fin n → ℂ) : Prop` is FALSE for any amplitude family that is not equal-modulus, and its docstring asser  
  ↳ fix: L3 (statement change on a published def). Two honest routes. (a) Fix the statement: add the missing Zurek hypothesis -- envariance constrains prob thr
- **U21__audit-022** [critical, conf 95, L3] `PhysProof/Foundations/Probability/MartinLofRandomness.lean:621-628 EffectiveMLTest (codeBo`  
  The module's own correction to the vacuity it discovered in s130 is itself degenerate: for ANY universal interpreter, EVERY sequence is `EffectiveMLRa  
  ↳ fix: L3 (structure field statement change on a published notion). The standard theory bounds the complexity of the TEST INDEX, not of the strings: a c.e. t
- **U21__audit-001** [major, conf 97, L1] `PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean:9 (@dashboard relevance), `  
  The s646/s787 correction to `K_hasGap_bounded`'s own docstring (which states plainly that the prose 'K(hasGap) at most 95' was FALSE since s646 — the   
  ↳ fix: Docstring/metadata only (no statement change): rewrite the five sites to say what is true -- `gapDetectorLength = gapDetectorUnaryAST.length = 29` cou
- **U21__audit-002** [major, conf 90, L1] `PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean:291 K_auxInterp_one / :306`  
  `K_not_computable`'s two-witness refutation rests on the junk-value branch of `kolmogorovComplexity`, not on a genuine complexity difference: K_auxInt  
  ↳ fix: Strengthen, preserving the statement verbatim (~25 LOC, L1): replace `auxInterp` with `auxInterp2 : eval := fun p => if p = 1 then some [0] else if p 
- **U21__audit-006** [major, conf 94, L3] `PhysProof/Foundations/AlgorithmicInfo/AlgorithmicProbability.lean:349-360 solomonoffPrior `  
  `solomonoffPrior` sums over ALL p : ℕ, never over `U.programs`, so the entire Part I apparatus (`KraftInequalityHolds`, `PrefixFreeSet.programs`, `Pre  
  ↳ fix: L3 (statement change on a def, so route via a proposal): restrict the prior's index to the declared program set -- `∑' (p : U.programs), if U.eval p.v
- **U21__audit-007** [major, conf 92, L1] `PhysProof/Foundations/AlgorithmicInfo/AlgorithmicProbability.lean:99-125 (REFERENCES); Kol`  
  The auto-enriched REFERENCES blocks carry DOI / arXiv / abstract / cited_by metadata belonging to DIFFERENT papers than the records they annotate. In   
  ↳ fix: L1: strip every `doi:`/`arxiv:`/`abstract:`/`cited_by:`/`open_access:` field whose publisher prefix disagrees with the record's own `url:`, leaving th
- **U21__audit-008** [major, conf 97, L1] `PhysProof/Foundations/Holography/AreaTheorem.lean:10 (@dashboard relevance), :75 (module h`  
  The module's headline empirical citation -- the first observational test of the area theorem -- is wrong in volume, page, year AND author list, in fou  
  ↳ fix: L1 metadata edit at all five sites: 'Isi, M., Farr, W. M., Giesler, M., Scheel, M. A. & Teukolsky, S. A. (2021). Testing the black-hole area law with 
- **U21__audit-009** [major, conf 95, L3] `PhysProof/Foundations/Holography/AreaTheorem.lean:228-236 HawkingAreaWitness`  
  `structure HawkingAreaWitness` -- docstring '**Hawking area theorem witness structure** ... exposing the area-theorem content at the Lean type level'   
  ↳ fix: L3 (structure signature change): add a fourth field `area_theorem : (final.value : ℝ) ^ 2 > (initial_primary.value : ℝ) ^ 2 + (initial_secondary.value
- **U21__audit-012** [major, conf 96, L1] `PhysProof/Foundations/Holography/AreaTheoremGW250114.lean:97-100 (NARRATIVE block)`  
  The NARRATIVE reports the two GW250114 area Measurements as '240,000 +- 12,000 km²' and '400,000 +- 20,000 km²'. Those are the RETIRED +-5% figures th  
  ↳ fix: L1: change the NARRATIVE to '(240,000 +- 24,000 km²)' and '(400,000 +- 40,000 km²)', and carry over the s647 provenance sentence so the +-10% is visib
- **U21__audit-015** [major, conf 93, L2] `PhysProof/Foundations/Holography/BekensteinBousso.lean:445-467 face_bekenstein_saturation_`  
  The three non-trivial 'faces' of the Tetrahedron are built by reusing `BekensteinBoussoTriangle` and stuffing measurements into fields whose NAMES the  
  ↳ fix: L2: give the faces their own type rather than reusing the semantic one. Either (a) `structure HolographicFace where v1 v2 v3 : Measurement` with role-

### U22__audit — 21 findings (2 major, 15 minor, 4 enhancement) · verifier pending

- **U22__audit-002** [major, conf 92, L1] `PhysProof/Foundations/Awareness/Sun.lean:48-51 (PLAIN block)`  
  The Plain-Language Gloss describes a claim this module does not make and that contradicts its headline theorem. PLAIN: 'how much computing would it ta  
  ↳ fix: Rewrite the PLAIN block to gloss THIS module: the Sun as a candidate on the four-item checklist — it passes the 'fridge is hot' item overwhelmingly (5
- **U22__audit-007** [major, conf 97, L1] `PhysProof/Foundations/Awareness/Empirical.lean:9,12,16,28,183,206 (and neighbour PhysProof`  
  Six sites attribute the hydrogen 1S-2S measurement used by rydberg_relative_agreement to 'Parthey et al., PRL 107, 203001 (2011)' (including a dashboa  
  ↳ fix: Replace 'Parthey 2011 / PRL 107, 203001 / doi 10.1103/PhysRevLett.107.203001' with 'Matveev et al. 2013 / PRL 110, 230801 / doi 10.1103/PhysRevLett.11

### U23__audit — 23 findings (2 major, 14 minor, 7 enhancement) · verifier pending

- **U23__audit-009** [major, conf 95, L3] `PhysProof/Foundations/Cognition/AwarenessBridge.lean:334-343 precisionBits_finite`  
  theorem precisionBits_finite (net : Finset X) : ∃ b : ℝ, precisionBits net = b is a tautology — every real-valued term equals some real (⟨_, rfl⟩). Th  
  ↳ fix: L3: replace with a content-bearing statement, e.g. (a) precisionBits_nonneg_of_nonempty : 0 < net.card → 0 ≤ precisionBits net, and (b) the actual con
- **U23__audit-010** [major, conf 90, L2] `PhysProof/Foundations/Cognition/AwarenessBridge.lean:160 (import PhysProof.Foundations.Awa`  
  The module is named AwarenessBridge, its dashboard header lists blockedBy: awareness_core and says 'the one theorem that closes the gap', yet NO decla  
  ↳ fix: Either (L1) state the actual bridge: e.g. theorem a2_entry_point (S : PhysicalAwareSystem) (hT : ThermodynamicGrounding S) (hK : IsCompact stateSpace)

### U24__audit — 18 findings (4 critical, 4 major, 7 minor, 3 enhancement) · verifier pending

- **U24__audit-001** [critical, conf 97, L3] `PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean:804 bisectLimit_is_eigenva`  
  The private axiom `bisectLimit_is_eigenvalue_axiom` (and hence the public theorem `bisectLimit_is_eigenvalue`) is FALSE: at the file's own s802 counte  
  ↳ fix: (L3) Do NOT keep the axiom: either (a) delete `bisectLimit_is_eigenvalue_axiom` and restate `bisectLimit_is_eigenvalue` with a `sorry` body and the hy
- **U24__audit-002** [critical, conf 96, L3] `PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean:841 bisectNth_converges_to`  
  The private axiom `bisectNth_converges_to_ith_axiom` is FALSE at the same countermodel with i = 0: the bisection for the smallest eigenvalue converges  
  ↳ fix: (L3) Same treatment as -001: delete the axiom, keep the theorem statement with `sorry` (or add the non-vanishing-minors hypothesis), add a kernel refu
- **U24__audit-003** [critical, conf 99, L3] `PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean:804 bisectLimit_is_eigenva`  
  KERNEL-CHECKED: `False` is derivable in the live environment from `bisectLimit_is_eigenvalue` alone. The probe proves `theorem bisectLimit_is_eigenval  
  ↳ fix: (L3, ~140 LOC, all written) Land the probe's lemmas in FiniteDimSpectral.lean next to the s802 section as the promised 'kernel-refuting' step (the fil
- **U24__audit-011** [critical, conf 99, L3] `PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean:841 bisectNth_converges_to`  
  KERNEL-CHECKED (companion to -002/-003): `False` is derivable from `bisectNth_converges_to_ith` alone. With the TRUE sorted spectrum e3 = ![-sqrt5, -2  
  ↳ fix: (L3) Same as -003: land both refutation theorems in FiniteDimSpectral.lean, register both axioms in `.refuted-axioms.json` (refuted_session = the land
- **U24__audit-004** [major, conf 92, L2] `PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean:138 signChanges / :152 cou`  
  Root cause of -001/-002: `signChanges` treats a zero minor followed by a nonzero as ONE change and a zero followed by zero as none, so at thresholds w  
  ↳ fix: (L2, ~250-400 LOC) Replace `countEigsBelow` by a provably-correct counter: compute the characteristic polynomial (Matrix.charpoly over Q is computable
- **U24__audit-012** [major, conf 93, L3] `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:5941 neural_extends_bf_g`  
  `neural_extends_bf_gap_detector` is listed in the module header as 'continuous extension of BF detector' and in .sorry-db as done/genuine, but its sta  
  ↳ fix: (L3) Either delete the stub and point the header at `neural_extends_bf_gap_detection_unconditional`, or restate it with the real target (`spectralGapM
- **U24__audit-013** [major, conf 95, L3] `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:5968 neural_output_compu`  
  The 'Connection to ItFromBit' theorem has conclusion `∃ (y : Fin k → Q), y = <closed expression>` and proof `⟨_, rfl⟩` -- the same `∃ lam, lam = X` sh  
  ↳ fix: (L3, ~25 LOC) Replace with a computable `def reluMLPRat (W₁ b₁ W₂ b₂ x) : Fin k → Q` and the genuine bridge theorem `reluMLP (W₁.map Rat.cast) (fun j 
- **U24__audit-015** [major, conf 90, L2] `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:715 coordPolynomialFunct`  
  The headline route does not use the ~4500 LOC of Yarotsky machinery. `coordPolynomialFunction_uniform_relu_approximable` DISCARDS its polynomial hypot  
  ↳ fix: (L2) Two honest options: (1) Reconnect: define `DeepReluMLP` (list of layers), prove `yarotskyDeepMLP`/`multiplyViaYarotskyDeep` are instances, prove 

### U25__audit — 15 findings (7 major, 4 minor, 4 enhancement) · verifier pending

- **U25__audit-001** [major, conf 97, L1] `PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean:1638-1649 (docstring of ``  
  The docstring asserts a demonstrably false fact about Lean's axiom accounting: "The downstream consumer benefits whenever `n` is fixed at a concrete `  
  ↳ fix: L1 docstring correction. Replace the '#print axioms on the specialised consumer sees only [...]' sentence with the true statement: 'the axiom stays in
- **U25__audit-002** [major, conf 96, L1] `PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean:60 (module NARRATIVE bloc`  
  The NARRATIVE says the local axiom `hermitian_eigenvalues0_continuous` is 'now structurally redundant for n <= 4 (those branches are pure-kernel) and   
  ↳ fix: L1 narrative correction plus an L1 proof edit: (a) rewrite the NARRATIVE sentence to say the axiom is live in `continuous_gapExtended`, `continuous_ga
- **U25__audit-003** [major, conf 93, L1] `PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean:902 `hermitian_middle_eig`  
  The name and docstring promise a fact about the middle eigenvalue band that the STATEMENT does not carry. The docstring says 'for any n >= 2, the SUM   
  ↳ fix: L1: add the missing equality as a companion lemma and strengthen the statement to a conjunction (never weaken): `theorem hermitian_middle_eigenvalues_
- **U25__audit-006** [major, conf 92, L3] `PhysProof/Foundations/ComputableAnalysis/PredictionEquivalence.lean:187 `physical_predicti`  
  The headline 'every physical prediction is computable' theorem carries no information about the Hamiltonian. Its conclusion is `exists gap n, gap = pr  
  ↳ fix: L3 (statement/taxonomy). Do not weaken anything: (a) correct the docstrings and the s205/s207 comment blocks to say explicitly that the bound relates 
- **U25__audit-007** [major, conf 94, L3] `PhysProof/Foundations/ComputableAnalysis/PredictionEquivalence.lean:237 `digital_physics_p`  
  The docstring says 'This theorem proves step 3: any prediction computation has a strictly positive energy cost bounded below by Landauer's principle.'  
  ↳ fix: L3 (statement change): restate as `theorem digital_physics_prediction_bootstrap (pred : PhysicalPrediction) (steps : N) (hs : 0 < steps) (T : R) (hT :
- **U25__audit-010** [major, conf 97, L1] `PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean:1757 `neural_extends_bf_g`  
  The whole s344-s347 arc (five proved eigenvalue-continuity slices, `spectralGapMatrix_continuous_for_n_le_4`, `continuous_gapExtended_for_n_le_4`) exi  
  ↳ fix: L1 (new theorem, no existing statement touched): add `neural_extends_bf_gap_detection_for_n_le_4` with the probe's body, plus `assert_no_sorry` and `#
- **U25__audit-014** [major, conf 95, L1] `PhysProof/Foundations/ComputableAnalysis/PredictionEquivalence.lean:8-9 (@dashboard `desc``  
  Two claims on the public dashboard surface are false as stated. (a) `relevance` says '... every measurement prediction can be computed to arbitrary pr  
  ↳ fix: L1 metadata edit: (a) restate `desc`/`relevance` as 'the computable-approximation pipeline for the spectral gap, with the eigenvalue-agreement step st

### U26__audit — 19 findings (8 major, 8 minor, 3 enhancement) · verifier pending

- **U26__audit-01** [major, conf 95, L3] `PhysProof/Foundations/ConstructorTheory/Task.lean:233-256 `Task.IsPossible` / `Task.IsImpo`  
  Possibility in this constructor theory is purely set-theoretic: `T.IsPossible ↔ (T.input = ∅ ∨ T.output.Nonempty)` and `T.IsImpossible ↔ (T.input.None  
  ↳ fix: L1 now: add `Task.isPossible_iff` / `Task.isImpossible_iff` to Task.lean as an honest disclosure lemma pair and say in the `Task.IsPossible` docstring
- **U26__audit-02** [major, conf 92, L1] `PhysProof/Foundations/ConstructorTheory/ImpossibilityTriangle.lean:69-77 module header 'St`  
  The file claims the three sides 'are all instances of `Task.IsImpossible`'. This is false for two of the three: (i) the no-cloning witness `quantum_no  
  ↳ fix: L1: correct the header/docstrings — the shared role is the enum `FundamentalImpossibility`, not `Task.IsImpossible`; state explicitly that one side ha
- **U26__audit-03** [major, conf 90, L3] `PhysProof/Foundations/ConstructorTheory/InformationMedium.lean:269-297 `quantum_no_cloning`  
  The theorem named 'quantum no-cloning' contains no quantum content: its hypothesis says the DIAGONAL map ψ ↦ (ψ,ψ) into the direct sum H ⊕ H preserves  
  ↳ fix: L3 statement upgrade preserving strength: keep the current theorem (rename to `diagonal_not_isometric` or similar and drop the quantum narration), and
- **U26__audit-04** [major, conf 92, L3] `PhysProof/Foundations/ConstructorTheory/InformationMedium.lean:158-176 `InformationMedium``  
  The structure cannot express the classical/quantum divide its docstring describes ('A substrate satisfying only 1 and 2 is a QUANTUM information mediu  
  ↳ fix: L3 statement change (strengthening, no weakening): tie the fields to their arguments — `distinguishable : … → ∃ m : Task S, m.input = A ∪ B ∧ m.output
- **U26__audit-05** [major, conf 90, L3] `PhysProof/Foundations/ConstructorTheory/InformationMedium.lean:230-234 `information_medium`  
  Body is the field projection `(classicalMedium S).copyable`; the field is trivially satisfiable (finding 4) and the statement holds for every type S —  
  ↳ fix: L3 taxonomy: register in `.inhabitation-only.json` (constant witness, no failing input) or retire the theorem once finding 4 lands and re-prove it wit
- **U26__audit-07** [major, conf 97, L1] `PhysProof/Foundations/ConstructorTheory/Task.lean:96-109 REFERENCES block`  
  Two of three PAPER entries carry a DOI that resolves to an unrelated 2022 article, and the third entry carries a machine-grafted Polish-language abstr  
  ↳ fix: L1: replace the two DOIs with 10.1098/rspa.2014.0540 (2015) and none (2025); delete the grafted abstract line. Consider extending `scripts/` citation-
- **U26__audit-08** [major, conf 96, L1] `PhysProof/Foundations/ConstructorTheory/InformationMedium.lean:99-120 REFERENCES block`  
  Three of four entries carry wrong DOIs or mismatched labels: 'Deutsch & Marletto 2015' → doi 10.14738/aivp.101.11792 (an unrelated 2022 image-processi  
  ↳ fix: L1: set D&M 2015 doi to 10.1098/rspa.2014.0540; set Wootters–Zurek 1982 doi to 10.1038/299802a0 (already the url); relabel the fourth entry as 'Wootte
- **U26__audit-09** [major, conf 96, L1] `PhysProof/Foundations/ConstructorTheory/MassGapAsImpossibility.lean:97-101 REFERENCES bloc`  
  `doi: 10.1142/9789814350198_0018` is attributed to the Clay problem description by Jaffe & Witten; it resolves to V. Gogokhia, 'A possible origin of t  
  ↳ fix: L1: remove the doi line (keep the Clay URL).

### U27__audit — 13 findings (4 minor, 9 enhancement) · verifier pending


### U28__audit — 22 findings (6 major, 12 minor, 4 enhancement) · verifier pending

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

### U29__audit — 19 findings (1 critical, 5 major, 10 minor, 3 enhancement) · verifier pending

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

### U30__audit — 15 findings (1 critical, 3 major, 5 minor, 6 enhancement) · verifier pending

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

### U31__audit — 21 findings (4 major, 15 minor, 2 enhancement) · verifier pending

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

### U32__audit — 25 findings (2 critical, 4 major, 13 minor, 6 enhancement) · verifier pending

- **U32__audit-001** [critical, conf 95, L3] `PhysProof/Foundations/Pregeometry/BenincasaDowkerAction.lean:136 (orderIntervalCount), :27`  
  `benincasaDowkerAction` is NOT the Benincasa-Dowker action. BD 2010 eq.(13) reads (1/hbar) S^(2)[C] = N - 2N_1 + 4N_2 - 2N_3 where N_i = number of (i+  
  ↳ fix: L3 (statement/definition change). Redefine `orderIntervalCount x y k := if (openCausalInterval x y).card = k then 1 else 0` (or define N_k directly as
- **U32__audit-002** [critical, conf 92, L3] `PhysProof/Foundations/Pregeometry/Triangle.lean:9,49-51,112,166-168,204-207 (+ Validation/`  
  The Triangle's causal-set vertex is "BD 2-chain action = 6 (Benincasa-Dowker 2010)" and the REFERENCES block states "BD 2D action on a 2-chain evaluat  
  ↳ fix: L3. (a) Correct the REFERENCES/docstring attributions: the 6 is a PhysProof artifact of a since-corrected definition, not a paper value. (b) Replace t
- **U32__audit-003** [major, conf 90, L3] `PhysProof/Foundations/Pregeometry/FaithfulEmbedding.lean:274-279 (VolumeFaithfulEmbedding.`  
  The "number half" condition measures the volume of the IMAGE POINT SET `map '' Set.Icc x y` (finitely many points) rather than the Alexandrov set of t  
  ↳ fix: L3 (statement change, strength-preserving): replace the field by `interval_volume : ∀ x y, M.volume {m | M.causalOrder (map x) m ∧ M.causalOrder m (ma
- **U32__audit-004** [major, conf 92, L3] `PhysProof/Foundations/Pregeometry/CausalDynamicalTriangulations.lean:143-162 (FoliatedMesh`  
  `SimplicialMesh.positive : ∀ v w, v ≠ w → 0 < edgeLengthSq v w` makes EVERY pair of distinct vertices an "edge" (nonzero length), so `FoliatedMesh.cau  
  ↳ fix: L3. Give `SimplicialMesh` an explicit edge relation (e.g. `adj : vertices → vertices → Prop` or a `SimpleGraph vertices`) and require positivity only 
- **U32__audit-005** [major, conf 92, L3] `PhysProof/Foundations/Pregeometry/DimensionalEmergence.lean:110-112 (graphBallSize), :121-`  
  `graphBallSize x r` filters on `causalVolume x y ≤ r ∨ causalVolume y x ≤ r`. For y INCOMPARABLE to x both intervals are empty (card 0 ≤ r), so every   
  ↳ fix: L3. Redefine `graphBallSize x r := (Finset.univ.filter (fun y => (x ≤ y ∧ causalVolume x y ≤ r) ∨ (y ≤ x ∧ causalVolume y x ≤ r))).card` (or use the l
- **U32__audit-006** [major, conf 85, L2] `PhysProof/Foundations/Pregeometry/BenincasaDowkerAction.lean:218-228 (bdBeta) vs docstring`  
  `bdBeta` code disagrees with its own docstring and with the Dowker-Glaser Table 2 values it cites. Code (even d): 2·(d/2)!/Γ((d+2)/(2d))·c_d^{2/d}; at  
  ↳ fix: L1/L2: replace the even branch by the Dowker-Glaser expression that yields β_2 = 4, β_4 = 4/√6 (β_d = 2·c_d^{2/d}/Γ((d+2)/d) for even d in their norma

### U33__audit — 9 findings (1 major, 3 minor, 5 enhancement) · verifier pending

- **U33__audit-001** [major, conf 95, L1 ] `PhysProof/Foundations/ProofEconomy/ExpositionChannel.lean:314 misleading_worse_than_flat (`  
  The headline theorem 'misleading/inverted emphasis is strictly worse than silent (flat)' is witnessed at d = uniformDist (Fin 2). At uniform d the fla  
  ↳ fix: Keep misleading_worse_than_flat (true) but re-docstring it as the Gibbs-strictness instance at even difficulty. ADD (L1, ~30 LOC, proofs in probe1.lea

### U34__audit — 25 findings (5 major, 15 minor, 5 enhancement) · verifier pending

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

### U35__audit — 10 findings (2 major, 5 minor, 3 enhancement) · verifier pending

- **U35__audit-001** [major, conf 92, L1] `PhysProof/Geometry/Riemannian/HodgeStar.lean:298 (def hodgeStar); 316 (hodgeStar_hodgeStar`  
  Nothing in the module pins `hodgeStar` to BE the Hodge star. The module header (line 40) and the def's own docstring (line 288) both state the operato  
  ↳ fix: Add the characterizing property as a theorem, preserving statement strength: `theorem hodgeStar_wedge_basis (S T : Finset (Fin n)) (h : S.card = T.car
- **U35__audit-002** [major, conf 95, L2] `PhysProof/Geometry/Riemannian/HodgeStar.lean:1-30 (dashboard header, `blocks: ym_action`),`  
  The completed Hodge star has zero consumers and the Yang-Mills road it claims to unblock runs on a rival object. `hodgeStar` and `codifferential` are   
  ↳ fix: Two steps, both statement-preserving. (a) L1: correct the Curvature.lean:650-663 docstring -- HodgeStar.lean exists and is proved, but supplies a line

### U36__audit — 22 findings (7 major, 12 minor, 3 enhancement) · verifier pending

- **U36__audit-001** [major, conf 97, L3] `PhysProof/Geometry/FiberBundle/Connection.lean:254 structure ConnectionForm`  
  `ConnectionForm G P M PB` is a SUBSINGLETON -- there is exactly one connection on every principal bundle in this framework. HALF of this is already kn  
  ↳ fix: L1 for the theorem, L3 for the repair. (a) Land `ConnectionForm.apply_eq_coords` and `instSubsingletonConnectionForm` in Connection.lean (~10 LOC, the
- **U36__audit-002** [major, conf 95, L1] `PhysProof/Geometry/FiberBundle/GaugeQuotient.lean:131 def GaugeQuotientSpace`  
  `GaugeQuotientSpace PB` -- documented as 'the true physical configuration space A/G of Yang-Mills theory', with dashboard `difficulty: hard` and REFER  
  ↳ fix: Keep the construction (it is the right shape) but stop narrating unreachable content. Add to GaugeQuotient.lean a kernel-checked `gaugeQuotient_subsin
- **U36__audit-003** [major, conf 96, L3] `PhysProof/Geometry/FiberBundle/Connection.lean:360 def ConnectionForm.IsFlat`  
  `IsFlat` is UNSATISFIABLE: no connection over a nonempty base is flat. The module header lists it as a main definition ('`ConnectionForm.IsFlat` -- th  
  ↳ fix: L3 statement change. Do not weaken: the honest fix is finding 001's repair (give TangentData a horizontal/vertical split so the pullback σ*ω is not fo
- **U36__audit-004** [major, conf 96, L1] `PhysProof/Geometry/FiberBundle/Connection.lean:386 def ConnectionForm.horizontalLift`  
  `horizontalLift ω p v` returns the ZERO tangent vector for every ω, p and v. Its docstring states the defining property -- 'the horizontal lift is the  
  ↳ fix: L1 now, L3 for the real repair. Land `horizontalLift_eq_zero` and `mem_horizontalSpace_iff` as theorems in Connection.lean (~10 LOC, the probe verbati
- **U36__audit-006** [major, conf 97, L1] `PhysProof/Geometry/FiberBundle/Connection.lean:1818 theorem holonomyGroup_one_mem`  
  The docstring opens with '**⚠ VACUOUS AS OF SESSION 788 -- this theorem currently proves nothing.** It consumes `parallelTransport_const_loop`, and so  
  ↳ fix: L1: replace the stale warning block with the same status paragraph `parallelTransport_const_loop` already carries -- 'Through s839 this was vacuous vi
- **U36__audit-013** [major, conf 95, L1] `PhysProof/Geometry/FiberBundle/BundleHorizontalLift.lean:503 and :576-581 (§ S5e)`  
  Two present-tense passages assert a live build guard that was deleted 62 sessions ago. :503 — 'the original PUnit derivation is again expressible from  
  ↳ fix: L1: put an s840 status banner at the head of § S5e in the same voice the module already uses for its other corrections — 'RESOLVED s840: both axioms d
- **U36__audit-014** [major, conf 95, L1] `PhysProof/Geometry/FiberBundle/Curvature.lean:716 IsYangMillsBundle, :734 IsSelfDualBundle`  
  All three classifying predicates hold for EVERY connection, so the classification they define is empty -- and in particular a connection is simultaneo  
  ↳ fix: L1, no statement change: extend the module's own PLACEHOLDER_TRIVIAL discipline from the theorems to the three definitions. Add the tag comment and on

### U37__audit — 21 findings (5 major, 10 minor, 6 enhancement) · verifier pending

- **U37__audit-003** [major, conf 97, L1] `PhysProof/Geometry/FiberBundle/ParallelTransportAlong.lean:327-334 (4 pins) and PhysProof/`  
  Eight `assert_not_axiom_matching ... uses "PhysProof.horizontalLift_ode_existence" / "...ode_uniqueness"` pins guard against axioms that NO LONGER EXI  
  ↳ fix: L1: delete the eight vacuous pins. `assert_pure_kernel` is already on every one of the guarded declarations (ParallelTransportAlong.lean:319-325, Hori
- **U37__audit-004** [major, conf 96, L1] `PhysProof/Geometry/FiberBundle/HorizontalVelocity.lean:88-92 ('What is honestly open'), :1`  
  The module header narrates an open-debt state that ended ~60 sessions ago, and names a build guard that no longer exists. Three concrete drifts: (1) '  
  ↳ fix: L1: rewrite the three passages in the past tense and against the current state -- the ODE pair was deleted in s840, its consumers (`horizontalLift_exi
- **U37__audit-005** [major, conf 93, L3] `PhysProof/Geometry/FiberBundle/GaugeTransformation.lean:493 yangMills_gauge_invariant_bund`  
  Two headline-named theorems -- 'The gauge action preserves the Yang-Mills action' and 'The Yang-Mills action is constant on gauge orbits' -- are prove  
  ↳ fix: L3 (taxonomy): register both declarations in `.inhabitation-only.json` (the curated registry the s888 D3b bucket consumes) with the reason 'proved ove
- **U37__audit-013** [major, conf 94, L1] `PhysProof/Geometry/FiberBundle/HorizontalLiftPicard.lean:270-292 (flatHorizontalLift_const`  
  The docstring describes the theorem as 'The flat connection (`gaugePotential = 0`) along which the lift moves at constant fibre velocity `v` ... The h  
  ↳ fix: L1 on the docstring + L1 strengthening. Rewrite the docstring to say what is proved: constant-drift ODE existence, used as the non-degenerate MOTION w
- **U37__audit-018** [major, conf 91, L3] `PhysProof/Geometry/FiberBundle/GaugeTransformation.lean:623-652 (opaque GribovAdmissibleTo`  
  The s787 repair replaced a FALSE unrestricted axiom with one guarded by `opaque GribovAdmissibleTopology (tau) : Prop`. The docstring says the predica  
  ↳ fix: L3 (permanent-marker addition, needs the honest-count taxonomy touched): add the tracked open obligation the repair implies -- `theorem gribovAdmissib

### U38__audit — 14 findings (1 critical, 4 major, 6 minor, 3 enhancement) · verifier pending

- **U38__audit-005** [critical, conf 97, L3] `PhysProof/Geometry/FiberBundle/UnitaryBundleLiftStatementAudit.lean:296 ThirdOrderDemand (`  
  `ThirdOrderDemand` — narrated as 'road-002's summit for the constant family', left as an unproved `def : Prop` whose docstring says 'proving it needs   
  ↳ fix: L1/L3: land `rectHolonomy_quatI_quatJ_closed` and `thirdOrderDemand_holds` (the probe verbatim) in UnitaryBundleLiftStatementAudit.lean or a new modul
- **U38__audit-001** [major, conf 95, L1] `PhysProof/Geometry/FiberBundle/PrincipalBundle.lean:56-61 (Implementation notes), :150-160`  
  The module Implementation-notes docstring and the NARRATIVE block both state that `PrincipalBundle` carries a local-triviality axiom ('...plus local t  
  ↳ fix: L1: correct the two prose blocks — replace 'plus local triviality axiom' / 'and local triviality' with an explicit statement that local triviality is 
- **U38__audit-004** [major, conf 90, L3] `PhysProof/Geometry/FiberBundle/UnitaryBundleLiftStatementAudit.lean:314 statement_audit_su`  
  The audit's omnibus summary claims to package finding (1), 'the ∃F form is gameable', and instantiates it at `H := 1`. At H = 1 the conjunct `∃ F, ‖1   
  ↳ fix: L3 (Lean statement change to a published audit theorem): replace `(1 : Quaternion ℝ)` by a holonomy value that is not near 1 — `quatI` is already in s
- **U38__audit-006** [major, conf 93, L1] `PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean:3336 quatSquare_exact_but_out_of_ran`  
  The docstring's stated reason is false. It says 'this development's O(ε²) machinery has never been checked against a case where the answer is independ  
  ↳ fix: L1: land `rectHolonomy_quatI_quatJ_closed` (probe verbatim) and rewrite the s886 docstring to say what is actually true — the quarter-turn instance is
- **U38__audit-007** [major, conf 95, L1] `.sorry-db records for PhysProof/Geometry/FiberBundle/PrincipalBundle.lean:260 transition_c`  
  Two of the four `.sorry-db` records for this module describe statements that are NOT the statements in the file, and in both cases the recorded versio  
  ↳ fix: L1: rewrite the three `description` fields in `.sorry-db` to the statements actually in the file — the cocycle with `g_VW * g_UV`, the gauge-transform

### U39__audit — 15 findings (5 major, 8 minor, 2 enhancement) · verifier pending

- **U39__audit-001** [major, conf 97, L1] `PhysProof/Interactive/Explore.lean:133-136,160-164 (comments on `#eval gapDetectorUnaryAST`  
  The entry-point file states four times that the BF gap detector 'is exactly 95 instructions' and asserts the Kolmogorov bound 'K(hasGap) <= 95'. The n  
  ↳ fix: Replace both blocks with the two numbers the artifact actually supports and say which measure each is: `gapDetectorUnaryAST.length = 29` (top-level AS
- **U39__audit-003** [major, conf 96, L1] `PhysProof/Interactive/Explore.lean:171-180 (`xorRule`, `xorCA`)`  
  `xorRule` is named for XOR and commented '-- Define a simple XOR rule (Rule 90 analog)', but it computes neither XOR nor Rule 90. Its value is `fun l   
  ↳ fix: Either (a) rename to what it computes — `neighbourOrRule` / `orRule_centreGated` — and drop the 'Rule 90 analog' comment; or (b) keep the name and fix
- **U39__audit-005** [major, conf 96, L1] `PhysProof/Interactive/Explore.lean:313-321 (Part 4 header)`  
  Part 4 hardcodes a sorry-frontier census that is stale in every figure: '24 open sorry tokens as of session 738 (682 provenance-verified closed)' and   
  ↳ fix: Replace the hardcoded figures with a pointer plus AUTO-STATE markers, e.g. 'The sorry frontier — <!-- AUTO-STATE:sorry-tokens -->33<!-- /AUTO-STATE:so
- **U39__audit-006** [major, conf 95, L1] `PhysProof/Interactive/Explore.lean:327-331 (Part 4, the 'attackable' list)`  
  The list of '8 attackable `_unconditional` companions' is wrong in six of its eight entries, and two of the errors invert the project's honesty policy  
  ↳ fix: Replace the enumerated list with the live 7 names above (or, better, stop enumerating: point at `make sorry-stats` / `.sorry-db` and keep only the two
- **U39__audit-007** [major, conf 94, L1] `PhysProof/Interactive/Explore.lean:310-311 (`#check @PhysProof.yang_mills_existence_and_ma`  
  The one-line gloss under the Clay-problem #check reads '-- The central claim: Yang-Mills theory exists with a mass gap'. The theorem's statement takes  
  ↳ fix: Rewrite the gloss to state what the type says: '-- Conditional form: GIVEN a nontrivial Yang-Mills Wightman theory with a mass gap and the right class

### U40__audit — 19 findings (2 major, 14 minor, 3 enhancement) · verifier pending

- **U40__audit-001** [major, conf 97, L1] `PhysProof/Mathlib/HilbertTensorProduct.lean:9 (@dashboard relevance), :42-60 (## Status), `  
  The module's Status section and its @dashboard `relevance` field narrate two OPEN sorrys at `FockSpace.lean:1418` (`BosonNParticleSpace.instCompleteSp  
  ↳ fix: Rewrite the '## Status' section and the @dashboard `desc`/`relevance` to the landed state: 'Consumed by FockSpace.lean:1553 (`BosonNParticleSpace`) an
- **U40__audit-002** [major, conf 95, L1] `PhysProof/Mathlib/SchurHadamard.lean:15 (@dashboard relevance) and :29 (NARRATIVE)`  
  The NARRATIVE states the Schur product theorem 'is needed inline so that the PermanentPosSemidef module can reduce the permanent bound to a tensor-of-  
  ↳ fix: Correct the NARRATIVE and @dashboard `relevance` to the truth: 'zero in-repo consumers today; kept as a pinned verbatim backport of Mathlib PR #37297 

### U41__audit — 28 findings (12 major, 12 minor, 4 enhancement) · verifier pending

- **U41__audit-001** [major, conf 92, L3] `PhysProof/Physics/Quantum/WheelerDeWitt.lean:197-201, 207-208, 220-221, 240-244 (WdwVsSton`  
  The three 'conceptual bridge' theorems wdw_vs_stone, page_wootters_mechanism and hartle_hawking_no_boundary state NOTHING. Each target is declared `op  
  ↳ fix: Replace each `opaque X : Prop` with a stated `def X : Prop := <real proposition>` over objects the file already has (e.g. for WdwVsStone: `∀ (w : Whee
- **U41__audit-003** [major, conf 93, L3] `PhysProof/Physics/Quantum/WheelerDeWitt.lean:145-171 (structure WheelerDeWittEquation, fie`  
  The structure named to carry 'real mathematical content' (docstring line 140-144) is inhabited by the identically-zero wave function: Ψ ≡ 0 satisfies   
  ↳ fix: Strengthen the `normalizable` field to carry the physical content, e.g. `normalizable : MeasureTheory.IntegrableOn (fun a => ‖waveFunction a‖^2) (Set.
- **U41__audit-007** [major, conf 94, L3] `PhysProof/Physics/QFT/Renormalization/EpsteinGlaser.lean:143-157 `def causallyPrecedes``  
  Two declarations named `causallyPrecedes` live in the SAME namespace `PhysProof` with OPPOSITE orientations. EpsteinGlaser.lean:155 defines `causallyP  
  ↳ fix: Pick ONE orientation and state it in both files. Recommended: keep CausalStructure.lean's ('x precedes y' = x in the past of y, matching the ≤ reading
- **U41__audit-008** [major, conf 93, L2] `PhysProof/Physics/QFT/Renormalization/EpsteinGlaser.lean:141 `namespace PhysProof` + :155 `  
  EpsteinGlaser declares its concrete Minkowski relation as the top-level constant `PhysProof.causallyPrecedes`, which SHADOWS the `export HasCausalOrde  
  ↳ fix: Move the EpsteinGlaser geometry into `namespace PhysProof.EpsteinGlaser` (the file's other decls too — scalingDegree, timeOrderedProduct, distribution
- **U41__audit-009** [major, conf 95, L3] `PhysProof/Physics/QFT/Renormalization/EpsteinGlaser.lean:330-336 `theorem timeOrderedProdu`  
  The `_unconditional` companion that is supposed to carry the genuine Bogoliubov content quantifies over spacetime points x y and assumes `causallyPrec  
  ↳ fix: Restate so the points are load-bearing, e.g. `∀ (f₁ f₂ : (Fin 4 → ℝ) → ℝ) (x y : Fin 4 → ℝ), causallyPrecedes y x → tsupport f₁ ⊆ ball x 1 → tsupport 
- **U41__audit-010** [major, conf 88, L3] `PhysProof/Physics/QFT/Renormalization/EpsteinGlaser.lean:189-192 `noncomputable def scalin`  
  The Steinmann scaling degree is defined as `sInf {ω : ℕ | ...}` — an infimum in ℕ over a set that can be EMPTY, and `Nat.sInf ∅ = 0`. For a distributi  
  ↳ fix: Return `ℕ∞` (or `EReal`) so that 'no ω works' maps to ⊤ rather than 0: `noncomputable def scalingDegree (T : ...) : ℕ∞ := sInf {(ω : ℕ∞) | ...}`; and 
- **U41__audit-012** [major, conf 85, L3] `.sorry-db records for PhysProof/Physics/QFT/Renormalization/EpsteinGlaser.lean:203 `distri`  
  Both records carry `proof_kind: "genuine"` while their own evidence says otherwise. The line-285 record's own attempt note reads: 'trivial witness T :  
  ↳ fix: Add `PhysProof.distribution_extension_exists_unconditional` and `PhysProof.distribution_extension_exists` to `.inhabitation-only.json` (s858 Bucket C 
- **U41__audit-014** [major, conf 90, L1] `PhysProof/Physics/QFT/TwoDimensional/YangMills2D.lean:152-161 (section doc), :174 `quadrat`  
  Everything named `_SU2` is indexed by `j : ℕ`, i.e. INTEGER spins only. The irreducible representations of SU(2) are labelled by half-integers j = 0,   
  ↳ fix: L1 half: replace the 'for simplicity' sentence at lines 154-156 with the real reason — 'j ranges over integer spins, i.e. the zero-N-ality sector of S
- **U41__audit-015** [major, conf 88, L3] `PhysProof/Physics/QFT/TwoDimensional/YangMills2D.lean:52-60 (module doc 'Role in PhysProof`  
  The module presents itself as 'the exact solution' of 2D Yang-Mills and as 'a validation target for the constructive QFT pipeline', concluding 'the ex  
  ↳ fix: Add the missing companion, e.g. `theorem massGap_2D_SU2_is_spectral_gap_unconditional : ∃ (H : (Fin 2 → ℂ) →L[ℂ] (Fin 2 → ℂ)) ... , sInf (spectrum ℂ H
- **U41__audit-016** [major, conf 93, L3] `.sorry-db records claiming file PhysProof/Physics/QFT/TwoDimensional/YangMills2D.lean line`  
  Six .sorry-db records for this file are marked `status: "done"` for declarations that have NEVER existed in any .lean file in the repository's entire   
  ↳ fix: Delete the six records (or reclassify provenance to a distinct `never-existed` value) and audit `.sorry-db` repo-wide for the same signature: `provena
- **U41__audit-024** [major, conf 92, L3] `PhysProof/Physics/QFT/Renormalization/EpsteinGlaser.lean:224-233 (timeOrderedProduct docst`  
  The file's central excuse is out of date. It says the stub 'should replace this stub once the tempered-distribution-valued type is available' (line 22  
  ↳ fix: Drop `tempered_dist` from the five .sorry-db `blocked_by` lists and rewrite the deferral notes to say what is actually missing (Hörmander's extension 
- **U41__audit-027** [major, conf 97, L1] `PhysProof/Physics/QFT/Renormalization/EpsteinGlaser.lean:87-128 (REFERENCES block)`  
  The REFERENCES block carries auto-enriched scholarly metadata that resolves to the WRONG papers, including three separate Epstein-Barr VIROLOGY hits a  
  ↳ fix: Apply the s647 treatment: strip url/doi/cited_by from the five bad entries and keep only the bibliographic text. The correct anchors are: Epstein & Gl

### U42__audit — 19 findings (9 major, 8 minor, 2 enhancement) · verifier pending

- **U42__audit-001** [major, conf 93, L3] `PhysProof/Physics/Classical/YangMillsClassical.lean:217-228 (class YMGaugeGroup, field isS`  
  `YMGaugeGroup` declares `isSimple : IsSimpleGroup G` — Mathlib's ABSTRACT-group simplicity (every normal subgroup is bot or top). This is FALSE for SU  
  ↳ fix: Replace field `isSimple : IsSimpleGroup G` with the Lie-group simplicity already used by the sibling class, i.e. either (a) make `YMGaugeGroup` extend
- **U42__audit-002** [major, conf 95, L3] `PhysProof/Physics/Classical/YangMillsClassical.lean:519-522 (theorem yangMillsAction_gauge`  
  The headline gauge-invariance theorem carries a hypothesis `hAdDeriv : forall x mu v, fderiv (fun y => Ad(gauge y) v) x (e_mu) = bracket (gaugeDeriv x  
  ↳ fix: Delete the `hAdDeriv` binder from `yangMillsAction_gauge_invariant`. This is a strict STRENGTHENING (same conclusion, fewer hypotheses) and it removes
- **U42__audit-003** [major, conf 97, L1] `PhysProof/Physics/Classical/Maxwell.lean:44`  
  The module header's 'Main definitions' list advertises `isU1YangMills : Maxwell is U(1) Yang-Mills (isomorphism)`. No such declaration exists anywhere  
  ↳ fix: Replace the bullet with the declarations that exist: '- `electromagneticTensor_eq_fieldStrength` : F_EM = F_YM for the U(1) bracket' and '- `maxwellAc
- **U42__audit-004** [major, conf 92, L1] `PhysProof/Physics/Classical/YangMillsClassical.lean:294-296 (docstring of yangMillsAction)`  
  The `yangMillsAction` docstring asserts: 'The overall sign convention gives S[A] >= 0 for compact gauge groups (where kappa is negative definite), ens  
  ↳ fix: Rewrite the sentence to the truth: the Lorentzian action is indefinite (S = (1/2g^2) * int (E^2 - B^2)-type); positivity of the energy is a property o
- **U42__audit-005** [major, conf 88, L3] `PhysProof/Physics/Classical/YangMillsClassical.lean:561-569 (def isYangMillsSolution)`  
  `isYangMillsSolution` is documented as 'A connection A satisfies the Yang-Mills equations iff D_A star F_A = 0', but the body is `forall x nu, (sum ov  
  ↳ fix: Insert the metric contraction, mirroring `isMaxwellSolution`: `forall x nu, (sum mu, sum alpha, minkowskiMetric mu alpha * covariantDerivative bracket
- **U42__audit-006** [major, conf 93, L3] `PhysProof/Physics/Classical/Noether.lean:450-489 (rotation_symmetry_implies_angular_moment`  
  The theorem named `rotation_symmetry_implies_angular_momentum_conservation` never uses rotation symmetry. Its rotational-invariance hypothesis `_hInva  
  ↳ fix: Close the gap rather than rename: prove `hInfInvar` FROM `_hInvar` by differentiating L(exp(s*xi)*q, exp(s*xi)*v) at s = 0, using Mathlib's `Matrix.ex
- **U42__audit-007** [major, conf 95, L2] `PhysProof/Physics/Classical/Noether.lean:167-193 (structure ActionSymmetry) and :227 (noet`  
  `ActionSymmetry` is never constructed anywhere in the repository, so `noether_conservation` — the module's declared main theorem — has never been inst  
  ↳ fix: (a) Build the missing witness and route one instance through the theorem: define `translationSymmetry (L) (hInvar : forall a x v, L.toFun (x+a) v = L.
- **U42__audit-012** [major, conf 90, L2] `PhysProof/Physics/Classical/YangMillsClassical.lean:308 (yangMillsAction) vs PhysProof/Tar`  
  Two Yang-Mills actions are defined over the SAME `GaugeField` / `fieldStrength` objects from this unit, with different signatures, different prefactor  
  ↳ fix: Land a normalisation/Wick bridge in the unit: `theorem yangMillsAction_eq_neg_euclidean_of_metricSignature` relating the two contractions, or at minim
- **U42__audit-019** [major, conf 88, L3] `.sorry-db records for PhysProof/Physics/Classical/ (28 records; 6 with kind=def)`  
  Six of this unit's 28 `.sorry-db` records are `kind: def` yet carry `status: done` and `proof_kind: genuine`, so they feed the project's headline 'don  
  ↳ fix: Add a seventh, non-proof bucket (or a `definition` kind exclusion) to `scripts/classify-proof-kind.py` so `kind in {'def','structure'}` records are re

### U43__audit — 20 findings (7 major, 10 minor, 3 enhancement) · verifier pending

- **U43__audit-001** [major, conf 97, L1] `PhysProof/Physics/CondensedMatter/BandGap.lean:11, :43, :166-170 (+ dashboard/src/html/glo`  
  Three narration surfaces in BandGap.lean, plus the live dashboard glossary, name `band_gap_it_from_bit` as an existing, proved, guard-protected declar  
  ↳ fix: Correct all four surfaces to name the five real guarded declarations and describe the ItFromBit link as an unnamed `example` forwarding to `it_from_bi
- **U43__audit-002** [major, conf 99, L1] `PhysProof/Physics/CondensedMatter/CrystalLattice.lean:241-246 (theorem BravaisLattice.reci`  
  The docstring of a PROVED, kernel-checked, assert_no_sorry-guarded theorem still narrates it as an open sorry: '**Duality spec for the reciprocal basi  
  ↳ fix: Rewrite the docstring head as '**Duality of the reciprocal basis (proved s649):** `<b_i, a_j> = 2*pi*delta_ij` ...' and drop the 'until it is proved /
- **U43__audit-003** [major, conf 95, L1] `PhysProof/Physics/CondensedMatter/TightBinding.lean:328-347 (theorem TightBindingHamiltoni`  
  The docstring asserts a property the statement does not carry: 'A genuine, multi-eigenvalue Hermitian (tight-binding) Hamiltonian H ... A strictly ric  
  ↳ fix: Two-line honest repair, no weakening: (a) rewrite the docstring to say what is proved - 'every tight-binding Hamiltonian, the zero one included, carri
- **U43__audit-004** [major, conf 90, L1] `PhysProof/Physics/CondensedMatter/BandGap.lean:1062-1077 (theorem ssh_has_band_gap)`  
  The headline docstring says 'The gap closes only when t1 = t2 (the critical point), which is a quantum phase transition.' That is false of the formali  
  ↳ fix: L1 half: replace the 'gap closes only when t1 = t2' sentence with what is proved - 'for N >= 2 and t1 != t2 the Hamiltonian is nonzero and traceless, 
- **U43__audit-005** [major, conf 93, L3] `PhysProof/Physics/CondensedMatter/BCSGapRatio.lean:45-59 (module 'Precision note (honest)'`  
  The module docstring's stated reason for the loose band `[3, 252/65] ~ [3.00, 3.88]` is false: 'A tighter band would require an in-house higher-precis  
  ↳ fix: Land the sharpening: (1) add the two gamma bounds above (~10 LOC, verbatim from the probe); (2) convert them to `e^gamma` bounds - the lower `e^gamma 
- **U43__audit-013** [major, conf 85, L1] `PhysProof/Physics/CondensedMatter/BandGap.lean:1041-1060 (HasBandGap), :1078 (ssh_has_band`  
  The milestone reuses `HasMassGap`, whose gap is measured FROM THE ORIGIN (`E((0,Delta)) = 0` and `E([Delta,inf)) != 0`, ClampedIntegral.lean:810-814),  
  ↳ fix: Do not weaken anything; make the convention explicit and provable. (a) Add to the `HasBandGap` docstring the sentence the file currently lacks: 'HasMa
- **U43__audit-019** [major, conf 92, L1] `PhysProof/Physics/CondensedMatter/JosephsonRelation.lean:9 (@dashboard desc), :238-246 (jo`  
  The 'exact quantum-metrology triangle' is presented as a tripwire on the CODATA literals - dashboard desc line 9: 'a 9th-digit drift in either SI lite  
  ↳ fix: L1 narration repair, and it makes the guard stronger by being accurate: state that the two identities are a CONSISTENCY lock between sibling definitio

### U44__audit — 22 findings (6 major, 11 minor, 5 enhancement) · verifier pending

- **U44__audit-001** [major, conf 95, L3] `PhysProof/Physics/Cosmology/CyclicUniverse/BoltzmannEntropy.lean:104 structure Coarsegrain`  
  `Coarsegraining D m` carries only `herm` (Hermitian) and `complete` (Sum M a = 1). Nothing forces the M a to be PROJECTORS (no idempotency `M a * M a   
  ↳ fix: Add the missing fields to `Coarsegraining` (statement-strengthening, never weakening): `idem : forall a, C.M a * C.M a = C.M a` and `orth : forall a b
- **U44__audit-002** [major, conf 93, L3] `PhysProof/Physics/Cosmology/CyclicUniverse/BoltzmannEntropy.lean:108 (field `dim`), :234 S`  
  `dim : Fin m -> Nat` is a FREE function with no relation whatsoever to `M`. The docstring says `dim a = dim H_a`, but nothing ties it to `M a` (the tr  
  ↳ fix: Add the field `dim_eq : forall a, ((C.dim a : Nat) : ℂ) = Matrix.trace (C.M a)` (for a projector, rank = trace), or derive `dim` rather than storing i
- **U44__audit-003** [major, conf 92, L3] `PhysProof/Physics/Cosmology/CyclicUniverse/CommensurabilityOrigin.lean:130-141 commensurab`  
  The theorem `commensurable_dense` is true, but the stated reason it is given -- 'at any finite energy resolution every spectrum IS commensurable to wi  
  ↳ fix: L3 on the narration, L1 on the mathematics. (a) Add the honest companion theorem that quantifies what density actually buys: `theorem psi_approx_error
- **U44__audit-004** [major, conf 96, L1] `PhysProof/Physics/Cosmology/CyclicUniverse/CommensurabilityOrigin.lean:113-115 commensurab`  
  'Together with `no_period_of_irrational` this closes the dichotomy: exact periodicity <-> rational ratios' is FALSE. Both named theorems run in the SA  
  ↳ fix: Prove the missing arrow rather than deleting the claim -- it is a genuinely reachable ~60 LOC lemma and it is the theorem this unit most wants (see fi
- **U44__audit-005** [major, conf 90, L3] `PhysProof/Physics/Cosmology/CyclicUniverse/BoltzmannBrainBound.lean:121-132 quantum_cyclic`  
  The unit's capstone is named `..._BB_safe` and its docstring calls conjunct (4) 'a non-degenerate Boltzmann-Brain-avoidance window ... so a period sho  
  ↳ fix: Make conjunct (4) about the model. Two honest options, both ~20 LOC: (a) minimal -- replace the constant with `exists w : R, 0 < w AND (10:R)^10 <= pe
- **U44__audit-009** [major, conf 90, L3] `PhysProof/Physics/Cosmology/CyclicUniverse/Spectrum.lean:115 Commensurable; Periodicity.le`  
  The unit formalizes the paper's condition on the ENERGIES; the paper states it on the energy DIFFERENCES. `Commensurable E omega := 0 < omega AND fora  
  ↳ fix: Add the differences-level layer alongside (do not replace) the current one, ~70 LOC, all reachable: (1) `def CommensurableDiff (E : Fin D -> R) (w : R

### U45__audit — 19 findings (1 critical, 4 major, 11 minor, 3 enhancement) · verifier pending

- **U45__audit-004** [critical, conf 97, L3] `PhysProof/Physics/GUT/Spin10Model.lean:268-286  private axiom baez_huerta_commutative_axio`  
  The 'crown jewel' Baez-Huerta commuting-diagram axiom `inclSU5_Spin10.comp inclSM = inclPS_Spin10.comp inclSM_PS` is FALSE for the objects it names. T  
  ↳ fix: Flip the U(1) exponents in `inclSM_PS_SU4` (PatiSalam.lean:187,190): `(alpha)^(1 : Z) . h` on the 3-block and `(alpha)^(-(3 : Z)) . 1` on the lepton e
- **U45__audit-003** [major, conf 97, L1] `PhysProof/Physics/GUT/GeorgiGlashow.lean:95-108 (REFERENCES block); same DOI at StandardMo`  
  Every GUT REFERENCES block cites 'Baez & Huerta' (the source for the Z6 quotient, Theorem 1, Corollary 1, and the SU(5) embedding of Sec 3.1) with doi  
  ↳ fix: Replace doi/url in all 16 REFERENCES lines with `doi: 10.1090/S0273-0979-10-01294-2` / `url: https://doi.org/10.1090/S0273-0979-10-01294-2` (or https:
- **U45__audit-005** [major, conf 97, L1] `PhysProof/Physics/GUT/SymmetryBreaking.lean:108-117 (REFERENCES block)`  
  Both REFERENCES entries attribute 'Georgi & Glashow (1974)' -- the 1974 PRL that founded SU(5) -- to doi 10.22215/etd/2024-16314, which is a 2024 Carl  
  ↳ fix: Replace both doi/url lines with 10.1103/PhysRevLett.32.438 (matching AnomalyCancellation.lean:134), split the second entry's 'Langacker §4.2' into its
- **U45__audit-008** [major, conf 98, L1] `PhysProof/Physics/GUT/SymmetryBreaking.lean:58-63 ('## Main definitions' in the module doc`  
  All three names the module docstring advertises as its main definitions do not exist -- not in this file and not anywhere in the repository: `GUTHiggs  
  ↳ fix: Rewrite lines 60-63 to name the actual declarations: `ScalarField` / `adjointHiggsPotential` / `gutBreakingVEV` / `vevStabilizer` / `stabilizer_is_sta
- **U45__audit-011** [major, conf 92, L3] `PhysProof/Physics/GUT/Spin10Model.lean:130-139 (axiom Spin10 + three instance axioms), :21`  
  Nothing anywhere in the repo constrains the two Spin(10) 'embeddings' to be embeddings, or Spin10 to be Spin(10). `inclSU5_Spin10 : SU5 ->* Spin10` an  
  ↳ fix: State what 'embedding' means: add `axiom inclSU5_Spin10_injective : Function.Injective inclSU5_Spin10` next to the map (and the PS analogue with its i

### U46__audit — 26 findings (6 major, 15 minor, 5 enhancement) · verifier pending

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

### U47__audit — 19 findings (1 critical, 3 major, 12 minor, 3 enhancement) · verifier pending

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

### U48__audit — 25 findings (1 critical, 7 major, 11 minor, 6 enhancement) · verifier pending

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

### U49__audit — 16 findings (4 major, 8 minor, 4 enhancement) · verifier pending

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

### U50__audit — 16 findings (1 critical, 4 major, 7 minor, 4 enhancement) · verifier pending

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

### U51__audit — 30 findings (11 major, 17 minor, 2 enhancement) · verifier pending

- **U51__audit-001** [major, conf 93, L3] `PhysProof/Physics/Quantum/SchrodingerEquation.lean:449 hydrogen_hamiltonian_selfadjoint_un`  
  The `_unconditional` companion is classified `genuine` in .sorry-db (tags ['honest-unconditional']) but is inhabitation-only: its conclusion `∃ H_hilb  
  ↳ fix: Add an entry to .inhabitation-only.json for `hydrogen_hamiltonian_selfadjoint_unconditional` with reason quoting its own docstring (this is exactly th
- **U51__audit-002** [major, conf 97, L1] `PhysProof/Physics/Quantum/SchrodingerEquation.lean:47-49 and :137-141 (module header '## S`  
  Two module-level narrations state that this file still carries sorrys. It carries none. The header says 'Remaining proofs (`born_rule_preserved`, `hyd  
  ↳ fix: Rewrite the '## Sorry status' section to: zero sorrys; `hydrogen_hamiltonian_selfadjoint` is CONDITIONAL-FORM (Kato–Rellich output taken as hypothesis
- **U51__audit-003** [major, conf 88, L3] `PhysProof/Physics/Quantum/SchrodingerEquation.lean:333 born_rule_preserved`  
  `born_rule_preserved` is conditional-form in substance and is classified `genuine`. Its hypothesis `hDerivZero : ∀ t, HasDerivAt (fun s => ∫ x, ‖ψ s x  
  ↳ fix: Add `born_rule_preserved_unconditional (m hm V ψ) (hschrod : schrodingerWavefunction m hm V ψ) (regularity...) : ∀ t, ∫ x, ‖ψ t x‖^2 = ∫ x, ‖ψ 0 x‖^2`
- **U51__audit-006** [major, conf 97, L1] `PhysProof/Physics/Quantum/HilbertSpaceQM.lean:730, :800, :822, :842, :886 (per-declaration`  
  Five per-declaration docstrings still narrate the Mandelstam-Tamm geodesic/cos² step as unfinished future work, while the SAME FILE proves it 400 line  
  ↳ fix: Rewrite the five docstring clauses to point forward to the landed results by name (e.g. :730 -> 'the geodesic step arccos√P(t) ≤ ΔE·t is `arccos_survi
- **U51__audit-007** [major, conf 96, L1] `PhysProof/Physics/Quantum/HilbertSpaceQM.lean:44-49 ('## Sorry status') and :122 (NARRATIV`  
  The module header and NARRATIVE describe a file that is roughly 700 lines out of date and mis-describe the degenerate `ehrenfest`. (a) '## Sorry statu  
  ↳ fix: Regenerate '## Sorry status' from the guard block (32 guarded theorems, zero sorrys, zero local axioms), add `survivalAmplitude`/`survivalProbability`
- **U51__audit-014** [major, conf 95, L1] `PhysProof/Physics/Quantum/BellTheorem.lean:131 LocalHiddenVariableModel (consumers at :244`  
  `LocalHiddenVariableModel` has NO term-level producer anywhere in the repository — every one of its ~18 occurrences is a `∀ (model : …)` or `¬ ∃ (mode  
  ↳ fix: Land the probe's `detLHV` (about 20 LOC) in BellTheorem.lean as the named LHV witness, mirroring `identityObservable`, plus `chsh_inequality_sharp : ∃
- **U51__audit-019** [major, conf 92, L1] `PhysProof/Physics/Quantum/CloningOptimality.lean:90-106 ('## Honest scope — what is NOT pr`  
  The module prices the cloning-optimality build on a reason that is false: 'PhysProof does not yet carry the CPTP/Choi-matrix formalism to state it at   
  ↳ fix: Rewrite the 'Honest scope' paragraph to name the real remaining obligations rather than a nonexistent missing formalism: (i) express the Bužek-Hillery
- **U51__audit-020** [major, conf 94, L1] `PhysProof/Physics/Quantum/BekensteinBound.lean:306 landauerBekensteinConsistent`  
  The module's whole stated purpose — the two-sided It-from-Bit constraint `n·T·ln2 ≤ E ∧ n ≤ 2πRE` — is a `def : Prop` with ZERO proved instances and z  
  ↳ fix: Land the probe's theorem in BekensteinBound.lean, next to `landauer_bekenstein_dual`, with the geometric reading in its docstring (`hRT` says the regi
- **U51__audit-021** [major, conf 90, L3] `PhysProof/Physics/Quantum/JacobsonDerivation.lean:732-733 VerlindeEntropicGravityHolds / .`  
  The unit's only axiom is a bare-Prop placeholder with no retirement plan naming an in-house file or LOC, in violation of PROTOCOLS.md's rule that 'the  
  ↳ fix: Do NOT close the axiom. Give it a real statement and a real plan: (a) replace the `opaque Prop` with a spelled-out proposition in the JacobsonData idi
- **U51__audit-026** [major, conf 93, L3] `PhysProof/Physics/Quantum/HarmonicOscillator.lean:44 ('Main definitions') and :339-341 (he`  
  Two unproved mathematical claims are stated as if established. (a) 'hermiteFunction : the energy eigenstates phi_n forming an ONB of L^2(R)' — an orth  
  ↳ fix: (1) Downgrade the 'Main definitions' line to what is proved: 'the orthonormal family φ_n (completeness/ONB not yet proved)'. (2) State the closed-form
- **U51__audit-030** [major, conf 86, L2] `PhysProof/Physics/Quantum/BellTheorem.lean:314 quantumCorrelation_singlet (consumed by :32`  
  The QUANTUM side of the project's Bell anchor is a stipulated formula, not quantum mechanics. `noncomputable def quantumCorrelation_singlet (theta_a t  
  ↳ fix: THE single most valuable theorem this unit can support in ~one session — derive the correlation instead of stipulating it:    theorem singlet_correlat

### U52__audit — 53 findings (15 major, 31 minor, 7 enhancement) · verifier pending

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

### U53__audit — 25 findings (1 critical, 9 major, 12 minor, 3 enhancement) · verifier pending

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

### U54__audit — 14 findings (3 major, 10 minor, 1 enhancement) · verifier pending

- **U54__audit-001** [major, conf 95, L1] `PhysProof/Util/AssertNotVacuous.lean:117-130 (isVacuous), comment at :128-130`  
  The in-code comment at :128 says the post-`whnf` branch catches a "reflexive relation revealed only after `whnf` (e.g. a `def`-wrapped `Eq`)". That is  
  ↳ fix: In `reflexiveArgs?` add the post-whnf concrete forms alongside the class projections — at minimum ``Nat.le``, ``Nat.lt`` is excluded by design, plus `
- **U54__audit-004** [major, conf 97, L1] `PhysProof/Util/AssertNotAxiom.lean:101-122 (assert_not_axiom_matching) — mechanism; live r`  
  13 live `assert_not_axiom_matching` pins name axioms that NO LONGER EXIST in the environment (`PhysProof.horizontalLift_ode_existence`, `PhysProof.hor  
  ↳ fix: Two parts, both in-unit. (1) MECHANISM: give `assert_not_axiom_matching` the built-in positive control its sibling in the same directory already has —
- **U54__audit-011** [major, conf 88, L1] `PhysProof/Util/AssertNotVacuous.lean:197-198 + :210 (`_anv_real` positive control) vs Phys`  
  The guard's own calibration fixture certifies as NON-vacuous exactly the statement shape the project elsewhere flags as vacuous. `_anv_real : ∃ n : Na  
  ↳ fix: Two steps, both L1 within this unit. (a) Retire `_anv_real` as the positive control and replace it with a fixture whose witness is genuinely constrain

### U55__audit — 27 findings (4 critical, 8 major, 13 minor, 2 enhancement) · verifier pending

- **U55__audit-012** [critical, conf 93, L3] `PhysProof/Validation/HeisenbergMetrologyTest.lean:~330 nagata_four_photon_visibility (and `  
  The recorded four-photon NOON visibility is WRONG. The file records V = 0.82 +- 0.06; Nagata et al. 2007 report V = 91 +- 6 %. The uncertainty matches  
  ↳ fix: Set `value := 91 / 100` (uncertainty already correct at 6/100), update the @experiment YAML row (`value: 0.91`), and update every docstring that quote
- **U55__audit-013** [critical, conf 94, L3] `PhysProof/Validation/HeisenbergMetrologyTest.lean: the `1/sqrt 2` threshold, used at the @`  
  The visibility threshold this file uses for BEATING THE SQL AT N=4 -- `1/sqrt 2` ~ 0.7071 -- is the paper's TWO-photon threshold, not its four-photon   
  ↳ fix: Land jointly with U55__audit-012. (1) Add `noncomputable def nagataSqlThresholdN4 : R := Real.sqrt (2/3)` with the derivation `1/sqrt(eta_i*N)` at eta
- **U55__audit-015** [critical, conf 92, L3] `PhysProof/Validation/InformationEngineTest.lean:~225 toyabe_info_engine_work_ratio (+ its `  
  QUANTITY CONFLATION. The record is declared as 'extracted work per feedback cycle normalised to the thermal energy kT, central value W / kT ~ 0.28' (u  
  ↳ fix: Split the conflated quantity into the two records the paper actually supports, both cited to the same sentence: (a) `toyabe_info_engine_work_kT` with 
- **U55__audit-019** [critical, conf 95, L3] `PhysProof/Validation/PageWoottersTimeEmergenceTest.lean -- the two Measurement names and d`  
  THE TWO OBSERVER ROLES ARE INVERTED THROUGHOUT. The file states that the INTERNAL observer sees the state as stationary and the EXTERNAL observer sees  
  ↳ fix: Swap the labels everywhere, keeping the numbers where they are: rename `moreva_2014_external_visibility` -> `moreva_2014_internal_visibility` (the int
- **U55__audit-006** [major, conf 97, L1] `PhysProof/Validation/CrossValidation.lean:36 (module header '### Agreement (interval overl`  
  Two surviving docstring sites still assert the exact claim the s797 audit RETRACTED: that the three glueball states 0++/2++/0-+ have PAIRWISE DISJOINT  
  ↳ fix: Rewrite both sites to the s797 shape, e.g. header: '- `glueball_spectrum_resolved` : the 0++ ground state (THE MASS GAP) is interval-disjoint from bot
- **U55__audit-009** [major, conf 96, L3] `PhysProof/Validation/EmpiricalDischarge.lean:~190 (structure EmpiricalDischarge, fields `s`  
  The fourth anti-degeneracy field of the EmpiricalDischarge certificate imposes NO constraint. `slackFactor : Q` is a FIELD of the same structure, free  
  ↳ fix: Promote slackFactor out of the fields into a structure PARAMETER so it is visible in every certificate's TYPE and cannot be tuned invisibly: `structur
- **U55__audit-010** [major, conf 93, L1] `PhysProof/Validation/ExpositionChannelTest.lean:11 (@dashboard desc), NARRATIVE ('THE RESU`  
  The file's headline rhetorical claim -- that the two proxies are INDEPENDENT and 'share no input data', which is what makes their 1.2-point agreement   
  ↳ fix: Downgrade the independence claim to what is true, in all four sites: 'the two proxies share their apparent-difficulty profile `a` (docstring character
- **U55__audit-014** [major, conf 80, L3] `PhysProof/Validation/HeisenbergMetrologyTest.lean:~350 nagata_phase_sensitivity_multiple (`  
  The datum 'Nagata 2007 phase-sensitivity multiple of SQL = 1.3 +- 0.1' does not appear in the cited paper. The full text of arXiv:0708.1385v2 contains  
  ↳ fix: Verify against the published Science 316, 726 (2007) text -- the arXiv v2 postdates publication, so absence there is strong but not conclusive. If the
- **U55__audit-016** [major, conf 88, L3] `PhysProof/Validation/InformationEngineTest.lean:~240 koski_set_demon_work_ratio (+ its @ex`  
  The recorded Koski 2014 work extraction, W/kT = 0.30 +- 0.15, excludes the value the paper actually reports. Koski et al. state that in the low-error   
  ↳ fix: Set `value := 4852/10000` (or, better, record it in the paper's own units as a fraction of kT ln 2: a `koski_work_fraction_of_szilard := 7/10` record,
- **U55__audit-017** [major, conf 88, L3] `PhysProof/Validation/InformationTheoryBenchmarksTest.lean: @experiment row `shannon_hartle`  
  The recorded datum VIOLATES the theorem it is filed as confirming, and the band was widened by 30 % to make it pass. Shannon-Hartley is a theorem: mea  
  ↳ fix: Adopt the COVibrationTest idiom, which preserves both facts and weakens nothing: (1) keep the datum; (2) add `theorem shannon_v92_ratio_not_consistent
- **U55__audit-018** [major, conf 87, L3] `PhysProof/Validation/InformationTheoryBenchmarksTest.lean:~285 micius_qkd_rate_ratio (+ it`  
  On the file's OWN stated units the recorded Micius ratio is wrong, and its provenance is not recorded. The docstring defines the denominator as the Lo  
  ↳ fix: Record the two source integers as their own facts so the ratio is reproducible rather than asserted -- `def micius_sifted_bits : Q := 1671072` and `de
- **U55__audit-020** [major, conf 90, L3] `PhysProof/Validation/PageWoottersTimeEmergenceTest.lean:~215 moreva_2014_internal_stationa`  
  Neither Moreva literal has a source in the cited paper, and the fidelity's REFERENT is misdescribed. The docstring says the 0.95 is the 'fidelity with  
  ↳ fix: Correct the fidelity docstring to what Fig. 3b measures (overlap of the reconstructed ququart state with the theoretical entangled |Psi>, conditioned 

### U55__empirical — 13 findings (6 major, 5 minor, 2 enhancement) · verifier pending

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

### U56__audit — 15 findings (2 critical, 7 major, 5 minor, 1 enhancement) · verifier pending

- **U56__audit-006** [critical, conf 94, L3] `PhysProof/Validation/QuantumCloningTest.lean:373-384 (sciarrino_1to3_phase_covariant_cloni`  
  The recorded 'measurement' F_cov = 0.833 +- 0.02 attributed to Sciarrino & De Martini, PRA 72, 062313 (2005) is that paper's THEORETICAL value, not it  
  ↳ fix: L3 (Lean statement change + public count). Either (a) re-encode the Measurement honestly with the paper's measured values -- e.g. two Measurements sci
- **U56__audit-007** [critical, conf 95, L3] `PhysProof/Validation/QuantumCloningTest.lean:352-363 (cummins_nmr_cloning_fidelity) + line`  
  The recorded 'measurement' F = 5/6 +- 0.01 attributed to Cummins, Jones et al., PRL 88, 187901 (2002) does not appear in that paper. The paper reports  
  ↳ fix: L3. Either drop the entry, or re-encode it as what the paper actually establishes (a qualitative universality demonstration, not a fidelity measuremen
- **U56__audit-001** [major, conf 95, L1] `PhysProof/Validation/ParticleZooTest.lean:636 (neutron_beta_decay_Q_value)`  
  The lock theorem's own headline docstring sentence states the WRONG Q value: it says `m_n - m_p - m_e = 0.78233341 MeV` exactly, while the kernel-chec  
  ↳ fix: L1 docstring edit: change the line-636 sentence to `m_n - m_p - m_e = 0.78233355931 MeV` (the value the theorem actually pins). No statement change.
- **U56__audit-002** [major, conf 93, L1] `PhysProof/Validation/ParticleZooTest.lean:616-619 (neutron_beta_decay_kinematically_open)`  
  Docstring narrates a provenance and three numbers that the file's own literals refuted in s738: it says 'From the encoded CODATA-2018-via-PDG-2024 lit  
  ↳ fix: L1 docstring edit: 'CODATA 2022 (m_p, m_e, m_n) + PDG 2024 literals', Q = 0.78233355931 MeV, combined sigma = 7.70e-7 MeV, margin ~ 1.0e6 sigma.
- **U56__audit-008** [major, conf 92, L1] `PhysProof/Validation/QuantumCloningTest.lean:185-195 ('## Epistemic status' block)`  
  The Epistemic-status block contradicts itself in adjacent bullets: bullet 2 says 'The Lamas-Linares, Cummins, and Sciarrino values are *experimental m  
  ↳ fix: L1 once 006/007 are settled: rewrite the block to state, per entry, whether the number is a cited measurement (Lamas-Linares 0.81 +- 0.01 -- verified 
- **U56__audit-009** [major, conf 90, L1] `PhysProof/Validation/QuantumCloningTest.lean:712-718 (perfect_cloning_impossible_structura`  
  The file's headline 'structural + empirical' bundle uses the WEAK structural half. `no_perfect_cloning_inner_preserving` quantifies over an existentia  
  ↳ fix: L1: add `perfect_cloning_impossible_tensor_and_empirical` conjoining `no_perfect_cloning_tensor` with `perfect_cloning_falsified` immediately after `n
- **U56__audit-010** [major, conf 93, L3] `PhysProof/Validation/QuantumSpeedLimitDatumTest.lean:53-56, 64-65, 84-85, 102-103 (consume`  
  `piHbarHalfJouleSeconds := (16566/10000) * 10^(-34)` is STRICTLY GREATER than pi*hbar/2, not a truncation of it. pi*hbar/2 = pi*(h/(2pi))/2 = h/4 EXAC  
  ↳ fix: L3 (a constant that a public axiom is stated against). Replace the truncation with the EXACT rational: `noncomputable def piHbarHalfJouleSeconds : R :
- **U56__audit-011** [major, conf 94, L1] `PhysProof/Validation/SolarComputeTest.lean:352-366 (sun_margin_falsifiable_on_source) and `  
  The theorem's docstring narrates a 19-orders-of-magnitude claim three times ('the biosphere sits >= 19 OOM below the Sun's photospheric ceiling', 'ref  
  ↳ fix: L1 (constant tightening inside an existing statement, no weakening): change `10 ^ 17` to `10 ^ 19` and `hbound : rate <= 10 ^ 28` to `rate <= 69 * 10 
- **U56__audit-013** [major, conf 91, L1] `PhysProof/Validation/UltimateLaptopTest.lean:298-321 (above_lloyd_ceiling_falsified); pros`  
  The file's sole named Popper falsifier is stated about the THEORETICAL CEILING literal, not about any measured device. The theorem proves `NOT lloyd_2  
  ↳ fix: L1: add `apple_m4_max_above_lloyd_ceiling_falsified : NOT apple_m4_max_2025_ops_per_second.consistentWith (Set.Ici ((55:R) * 10^49))` (and the same fo

### U56__empirical — 13 findings (3 major, 8 minor, 2 enhancement) · verifier pending

- **U56__empirical-001** [major, conf 92, L3] `PhysProof/Validation/QuantumCloningTest.lean:346 sciarrino_1to3_phase_covariant_cloning (M`  
  The record encodes the THEORETICAL optimum F_cov(1->3)=0.833 as the EXPERIMENTAL result of Sciarrino & De Martini PRA 72, 062313 ('Reported F_cov ≈ 0.  
  ↳ fix: Split the record. (a) Rename the existing literal to a Theoretical record (lab 'Theoretical — odd-M phase-covariant law', uncertainty 1/3000 truncatio
- **U56__empirical-002** [major, conf 88, L3] `PhysProof/Validation/UltimateLaptopTest.lean:206 apple_m4_max_2025_ops_per_second (value :`  
  The record's own source formula does not reproduce its value: 16 × 4.5e9 × 2 = 1.44e11 ops/s, two orders of magnitude below the encoded 1.5e13 ± 0.5e1  
  ↳ fix: Make source, value and interval agree on ONE quantity: either (i) CPU ops/s from the stated formula — value := 144 * 10^9 (or 108e9 with 12 P-cores), 
- **U56__empirical-011** [major, conf 85, L3] `PhysProof/Validation/QuantumCloningTest.lean:318 cummins_nmr_cloning_fidelity (value := 83`  
  Cummins et al. (PRL 88, 187901; arXiv quant-ph/0111098) report NO numerical experimental clone fidelity. The only '5/6' in the paper is the theoretica  
  ↳ fix: Re-label the record honestly: either (i) convert it to a Theoretical record of the BH marginal as implemented (lab 'Theoretical — BH network marginal 

### U57__audit — 21 findings (5 major, 10 minor, 6 enhancement) · verifier pending

- **U57__audit-004** [major, conf 80, L3] `PhysProof/Validation/CondensedMatter/GrapheneQHETest.lean:240 graphene_rxy_nu2, :267 graph`  
  Two of the four graphene benchmark nodes are theoretical constants registered as experimental measurements, so their consistency theorems have no empi  
  ↳ fix: L3 (statement/provenance, taxonomy): split provenance rather than deleting content. (a) Set `source`/`doi` on the two R_K-derived nodes to the SI Broc
- **U57__audit-012** [major, conf 95, L2] `PhysProof/Validation/CondensedMatter/JosephsonTest.lean:278 josephson_cgpm_consistent_with`  
  The theorem's name, its docstring and the module's Main-results line all say it proves the CGPM-1988 window contains the SI-2019 EXACT value 483597.84  
  ↳ fix: Two options, both preserving strength. (L2) rename to `josephson_cgpm_selfband_consistent`, add the same self-band disclosure the file's pass-28 insta
- **U57__audit-013** [major, conf 94, L2] `PhysProof/Validation/CondensedMatter/SuperconductorTest.lean:230 nb_critical_temp, :244 yb`  
  Three `dimension` tags carry stated reasons that are false, and the same physical quantity is tagged two different ways inside this one directory. `nb  
  ↳ fix: L1/L2, no statement changes -- the field is metadata, not used by `consistentWith`. (a) Retag `nb_critical_temp` and `ybco_critical_temp` as `Dimensio
- **U57__audit-014** [major, conf 85, L1] `PhysProof/Validation/CondensedMatter/SuperconductorTest.lean:208 london_penetration_al vs `  
  Two files in this directory give aluminum's London penetration depth as two disjoint numbers, both attributed to the same textbook and the same DOI. `  
  ↳ fix: L1: reconcile in-source. Tinkham Table 2.2's 16 nm is the clean-limit London depth lambda_L(0); 50 nm is the measured/effective depth in real (impure,
- **U57__audit-015** [major, conf 88, L1] `PhysProof/Validation/CondensedMatter/SuperconductorTest.lean:194 bcs_gap_ratio (and :260 b`  
  The directory carries three records of the quantity both files call UNIVERSAL (2*Delta/k_B T_c), and two of them are provably disjoint: `bcs_gap_ratio  
  ↳ fix: L1, ~10 LOC, strengthening only: (a) add `theorem bcs_ratio_records_in_tension : bcs_gap_ratio.disjointFrom bcs_ratio_aluminum` (verified above) with 

### U57__empirical — 17 findings (7 major, 10 minor) · verifier pending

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

### U58__audit — 14 findings (4 major, 6 minor, 4 enhancement) · verifier pending

- **U58__audit-002** [major, conf 99, L1] `PhysProof/Validation/CosmologyGravity/CMBTest.lean:185 hubble_shoes (docstring)`  
  The `hubble_shoes` docstring asserts 'The Hubble tension: 5σ discrepancy with Planck.' The same file's kernel-checked `hubble_tension_ge_four_sigma` (  
  ↳ fix: L1 docstring edit: change line 185 to 'The Hubble tension: ~4.85σ discrepancy with Planck on the encoded literals (see `hubble_tension_ge_four_sigma`)
- **U58__audit-007** [major, conf 84, L2] `PhysProof/Validation/CosmologyGravity/GravitationalWaveTest.lean:305 ligo_bbh_count (+ @ex`  
  `ligo_bbh_count` encodes 90 and is labelled a BINARY BLACK HOLE count at four sites (declaration name `ligo_bbh_count`; `experimentName := "LIGO/Virgo  
  ↳ fix: L2 (public rename): rename to `ligo_cbc_count`, set `experimentName := "LIGO/Virgo compact-binary-coalescence count (O1-O3)"`, and fix the docstring/N
- **U58__audit-010** [major, conf 97, L1] `PhysProof/Validation/CosmologyGravity/PrecisionGRTest.lean:247 gw_speed_ratio + :294 Testa`  
  The GW170817 speed-of-gravity datum is transcribed TWICE in this directory -- `speed_of_gravity` (GravitationalWaveTest.lean) and `gw_speed_ratio` (Pr  
  ↳ fix: L1 for the band (ratchet-legal tightening, never widening): retarget `GWSpeedTest.theoreticalBound` to the s889 band `Set.Icc (1 - 1e-14) (1 + 1e-14)`
- **U58__audit-011** [major, conf 96, L1] `PhysProof/Validation/CosmologyGravity/ (all 10 files; purity claims at BlackHoleShadowTest`  
  Four files in this unit assert purity in prose -- 'Zero sorrys, zero axioms' (BlackHoleShadowTest NARRATIVE) and 'No sorrys, no axiom dependencies bey  
  ↳ fix: L1: hand-add an `assert_no_sorry <name>` block at the end of each file for its headline declarations (the *_consistent theorems, the *_long_chain_* th

### U58__empirical — 17 findings (1 major, 9 minor, 7 enhancement) · verifier pending

- **U58__empirical-002** [major, conf 75, L3] `PhysProof/Validation/CosmologyGravity/BBNDeuteriumTest.lean:393-404 (instance TestablePred`  
  A published 2022 determination of the SAME observable (primordial Yp) lands OUTSIDE the encoded helium theory band [0.24, 0.26]: EMPRESS VIII (Matsumo  
  ↳ fix: Add `bbn_helium4_observed_empress2022 : Measurement` (0.2370 +- 0.0034, symmetric superset) with an honest-negation theorem `¬ bbn_helium4_observed_em

### U59__audit — 25 findings (2 critical, 10 major, 9 minor, 4 enhancement) · verifier pending

- **U59__audit-002** [critical, conf 92, L3] `PhysProof/Validation/ParticlePhysics/BellTest.lean:255-267 (def giustina2015) and 269-281 `  
  The Giustina 2015 and Shalm 2015 Measurement records assert CHSH S-values (2.36 +- 0.10 and 2.37 +- 0.09) that appear NOWHERE in the papers they cite.  
  ↳ fix: Two honest options, neither weakening any statement. (a) Preferred: replace the two records' payloads with the quantities the papers actually report -
- **U59__audit-003** [critical, conf 92, L3] `PhysProof/Validation/ParticlePhysics/CHSHLoopholeFreeTest.lean:176-198 (def shalm_chsh, de`  
  The same two unsourced CHSH S-values as U59__audit-002 are mirrored here as `shalm_chsh` (2.37 +- 0.09) and `giustina_chsh` (2.36 +- 0.10), and are th  
  ↳ fix: Fix in lockstep with U59__audit-002 (the two files are pinned by `chsh_cross_file_measurement_coherence`, so a one-sided edit fails the build — which 
- **U59__audit-001** [major, conf 95, L1] `PhysProof/Validation/ParticlePhysics/BellTest.lean:245-253 (def aspect1982); REFERENCES bl`  
  The `aspect1982` Measurement is a citation chimera: it carries the TITLE of Aspect-Grangier-Roger PRL 49, 91 (1982), the AUTHORS of Aspect-Dalibard-Ro  
  ↳ fix: Re-point the record at its actual source: source := 'Aspect, Grangier & Roger, Phys. Rev. Lett. 49, 91 (1982)', doi := '10.1103/PhysRevLett.49.91'; co
- **U59__audit-005** [major, conf 90, L1] `PhysProof/Validation/ParticlePhysics/AsymptoticFreedomTest.lean:240-250 (def alpha_s_1tev)`  
  `alpha_s_1tev` = 0.0876 +- 0.0047 is attributed to 'CMS, Eur. Phys. J. C 75, 186 (2015)', doi 10.1140/epjc/s10052-015-3376-y. That DOI/page is CMS's 3  
  ↳ fix: Set source := 'CMS Collaboration, Eur. Phys. J. C 75, 288 (2015)', doi := '10.1140/epjc/s10052-015-3499-1'; fix the REFERENCES entry's page (288, not 
- **U59__audit-009** [major, conf 93, L1] `PhysProof/Validation/ParticlePhysics/ConstructiveQFTTest.lean REFERENCES block, the Migdal`  
  'Migdal, "Recursion Equations in Gauge Field Theories", Phys. Lett. B 69, 421 (1975)' with doi 10.1016/0370-2693(75)90587-6 names a paper that does no  
  ↳ fix: Replace the entry with the real locator: A. A. Migdal, 'Recursion equations in gauge field theories', Zh. Eksp. Teor. Fiz. 69, 810 (1975) [Sov. Phys. 
- **U59__audit-010** [major, conf 88, L2] `PhysProof/Validation/ParticlePhysics/ConstructiveQFTTest.lean:355-406 (bakryEmeryCurvature`  
  Five declarations are duplicated verbatim between these two files (root namespace here, `PhysProof.*` there), and the session-647 HONESTY NOTE that wa  
  ↳ fix: L2. Delete the local copies from ConstructiveQFTTest.lean, import PhysProof.Algebra.LieGroup.SpecialOrthogonalGroup, and reference `PhysProof.bakryEme
- **U59__audit-011** [major, conf 90, L3] `PhysProof/Validation/ParticlePhysics/ConstructiveQFTTest.lean:408-440 (def fourthHaarMomen`  
  `def fourthHaarMoment_SUN (_N : N) : N := 2` discards its argument and returns the constant 2. Its name and docstring assert a Haar-measure fact -- mu  
  ↳ fix: Three parts, none weakening anything. (1) Delete the false sentence about N = 1, or state the truth: mu_4 = 1 for N = 1 and mu_4 = 2 for N >= 2 -- whi
- **U59__audit-014** [major, conf 94, L1] `PhysProof/Validation/ParticlePhysics/GlueballTest.lean: NARRATIVE block line 145; file-hea`  
  The s797 record correction (Morningstar & Peardon 1999 -> Chen et al. 2006, and the restoration of the dropped +-80/+-120 MeV systematics) landed on t  
  ↳ fix: Docstrings only. (a)+(d) Replace 'Morningstar & Peardon 1999' with 'Chen et al. 2006' and '1.71 +- 0.05' with '1.710 +- 0.094 (stat (+) syst)' in the 
- **U59__audit-016** [major, conf 93, L1] `PhysProof/Validation/ParticlePhysics/HiggsTest.lean:13-23 (def higgs_mass_combined); REFER`  
  `higgs_mass_combined` = 125.25 +- 0.17 GeV is attributed to 'ATLAS & CMS Collaborations, Nature 607, 52-59 (2022)', doi 10.1038/s41586-022-04893-w. Tw  
  ↳ fix: Re-point the record at the source of the number. If 125.25 +- 0.17 is wanted, cite PDG (Workman et al., PTEP 2022 083C01, doi 10.1093/ptep/ptac097) as
- **U59__audit-019** [major, conf 94, L3] `PhysProof/Validation/ParticlePhysics/MuonGMinus2Test.lean: @dashboard `desc` (line 9) and `  
  The file's published narration asserts as CURRENT a claim the field retracted sixteen months ago. `desc:` reads 'Muon anomalous magnetic moment -- 5 s  
  ↳ fix: Nothing existing is weakened or deleted -- the WP20 theorems stay, correctly labelled as the WP20-relative historical tension. Add (a) `def muon_amu_s
- **U59__audit-021** [major, conf 92, L2] `PhysProof/Validation/ParticlePhysics/QCDTest.lean:123-128 (theorem su3_gauge_dimension_ker`  
  `su3_gauge_dimension_kernel_check : su3_gauge_dimension.value = (Fintype.card (Fin 8) : Q)` is `8 = 8`. Its name says 'kernel_check' and its docstring  
  ↳ fix: Strengthen the statement rather than weaken the claim, ~10 LOC. Add `import PhysProof.Geometry.FiberBundle.Curvature` (Validation -> Geometry is alrea
- **U59__audit-022** [major, conf 90, L3] `PhysProof/Validation/ParticlePhysics/QuarkMassTest.lean:70-81 (def charm_quark_mass); the `  
  `charm_quark_mass.uncertainty` is encoded as 4/1000 while the file itself records that PDG 2024 publishes 1.2730 +- 0.0046 GeV. The stored sigma is 13  
  ↳ fix: Set `uncertainty := 46 / 10000` (and optionally `value := 12730 / 10000` for symmetry with the published digits), then re-run the two consumers. `char

### U59__empirical — 16 findings (7 major, 8 minor, 1 enhancement) · verifier pending

- **U59__empirical-001** [major, conf 92, L3] `PhysProof/Validation/ParticlePhysics/BellTest.lean:266 giustina2015 (S = 2.36 ± 0.10), :28`  
  The two records encode CHSH S-values 'S = 2.36 ± 0.10' (Giustina 2015, PRL 115 250401) and 'S = 2.37 ± 0.09' (Shalm 2015, PRL 115 250402) and the docs  
  ↳ fix: Do not keep the numbers. Either (a) retire the four Measurement records and the YAML entries and the dependent theorems (the Hensen 2015 and Storz 202
- **U59__empirical-002** [major, conf 90, L1] `PhysProof/Validation/ParticlePhysics/BellTest.lean:252 aspect1982 (source/doi fields), REF`  
  The value S = 2.70 ± 0.015 (published S_expt = 2.697 ± 0.015) is the two-channel-polarizer result of Aspect, Grangier & Roger, PRL 49, 91 (1982), DOI   
  ↳ fix: L1 metadata fix: set source := 'Aspect, Grangier & Roger, Phys. Rev. Lett. 49, 91 (1982)', doi := '10.1103/PhysRevLett.49.91', fix the REFERENCES auth
- **U59__empirical-003** [major, conf 95, L1] `PhysProof/Validation/ParticlePhysics/AsymptoticFreedomTest.lean:180 alpha_s_1tev (value 0.`  
  CMS EPJC 75, 186 (2015) (arXiv:1410.6765) Table 5 gives, for the highest bin (pT 905-2116 GeV, Q = 1007 GeV), alpha_s(Q) = 0.0866 +0.0057 −0.0036. The  
  ↳ fix: Keep the kernel interval if desired (it is a superset-preserving symmetrization) but state the provenance honestly: docstring/YAML 'published 0.0866 +
- **U59__empirical-007** [major, conf 93, L1] `PhysProof/Validation/ParticlePhysics/HiggsTest.lean:~112 higgs_mass_combined (experimentNa`  
  m_H = 125.25 ± 0.17 GeV is not an 'ATLAS+CMS combined' measurement from Nature 607, 52 (2022). That DOI is the ATLAS-only paper 'A detailed map of Hig  
  ↳ fix: L1 metadata: source := 'PDG 2022, Workman et al., PTEP 2022 083C01 (Higgs boson listing, world average)', doi 10.1093/ptep/ptac097, experimentName 'Hi
- **U59__empirical-008** [major, conf 95, L3] `PhysProof/Validation/ParticlePhysics/MuonGMinus2Test.lean: muon_amu_sm (~line 150, 1165918`  
  The file's headline — a >5σ experiment-vs-SM anomaly, kernel-'derived' — is arithmetic on a superseded SM value. The Muon g-2 Theory Initiative's 2025  
  ↳ fix: L3 (statement/taxonomy): add a second SM record muon_amu_sm_wp25 = 116592033(62)e-11 (arXiv:2505.21476 / Phys. Rep. 2025) and a final-experiment recor
- **U59__empirical-009** [major, conf 90, L3] `PhysProof/Validation/ParticlePhysics/LambShiftTest.lean: lamb_shift_2s_2p (~line 145, Lund`  
  (a) A newer, 3× more precise measurement exists and lies outside the encoded record: Bezginov et al., Science 365, 1007 (2019) measured the classic 2S  
  ↳ fix: L3: add lamb_shift_2s_2p_bezginov2019 (1057.8298 ± 0.0032 MHz, doi 10.1126/science.aau7807) and a kernel theorem that it is disjoint from the LP recor
- **U59__empirical-014** [major, conf 88, L1] `PhysProof/Validation/ParticlePhysics/QuarkMassTest.lean:~205 bottom_quark_mass (4.183 ± 0.`  
  PDG 2026 (quark-masses review eq. 60.24) gives m_b(m_b) = 4.196 ± 0.012 GeV; the new central 4.196 lies OUTSIDE the record's encoded 1σ interval [4.17  
  ↳ fix: L1/L3: refresh bottom_quark_mass to PDG 2026 (4.196 ± 0.012) or add a 2026 record with a kernel lock that the two editions' intervals are disjoint (ed

### U60__audit — 15 findings (2 major, 9 minor, 4 enhancement) · verifier pending

- **U60__audit-001** [major, conf 88, L3] `PhysProof/Validation/ParticlePhysics/SpectralTest.lean:277 (energy_ratio_1s_2s) and :379 (`  
  The file's headline structural prediction and its matching falsification chain carry no hydrogen physics in their statements. `energy_ratio_1s_2s : ((  
  ↳ fix: Restate at full strength, preserving (not weakening) the claim. (1) `theorem energy_ratio_1s_2s (R_inf : Q) (hR : R_inf != 0) : (-R_inf/(2:Q)^2)/(-R_i
- **U60__audit-002** [major, conf 92, L3] `PhysProof/Validation/ParticlePhysics/SpectralTest.lean:497-508 (rydbergFrequency_matches_d`  
  The pass-22 'matches derived' lock advertises a residual and a slack figure that are wrong by two to three orders of magnitude, in the direction that   
  ↳ fix: Two parts. (a) L1: correct the three figures in the docstring to residual 19298 Hz / 5.9x10^-12 relative / ~1.3x10^6 x slack. (b) L3 (statement streng

### U60__empirical — 12 findings (3 major, 6 minor, 3 enhancement) · verifier pending

- **U60__empirical-001** [major, conf 95, L2] `PhysProof/Validation/ParticlePhysics/TopQuarkTest.lean:161-169 (`top_mass_cms`); also line`  
  `top_mass_cms` (172.52 ± 0.33 GeV) is labeled a CMS-only 2024 measurement citing 'Phys. Rev. Lett. 132, 252001 (2024)' / DOI 10.1103/PhysRevLett.132.2  
  ↳ fix: Re-label the record as the ATLAS+CMS Run-1 combination: experimentName 'Top quark mass (ATLAS+CMS 7+8 TeV combination 2024)', source 'ATLAS and CMS Co
- **U60__empirical-002** [major, conf 95, L3] `PhysProof/Validation/ParticlePhysics/TopQuarkTest.lean:173-181 (`top_mass_atlas`); also li`  
  `top_mass_atlas` = 172.52 ± 0.42 GeV cites 'ATLAS Collaboration, arXiv:2404.06586 (2024)'. arXiv:2404.06586 is a pure-mathematics paper (Pavlovic & Su  
  ↳ fix: Replace with a real ATLAS measurement, e.g. ATLAS 7+8 TeV combination m_t = 172.69 ± 0.48 GeV (Eur. Phys. J. C 79 (2019) 290, DOI 10.1140/epjc/s10052-
- **U60__empirical-005** [major, conf 90, L3] `PhysProof/Validation/ParticlePhysics/WBosonTest.lean:51-63 (@experiment `w_boson_mass_cdf``  
  The CDF II anomaly (80.4335 ± 0.0094 GeV, ~7σ from the SM fit) is published in data/experiment-benchmark.json as PASSING the 'SM prediction' bound, wh  
  ↳ fix: Tighten the CDF record's theory_bound to the file's own SM window '[80.339, 80.375]' (ratchet-legal tightening), set pass: false, and tag it as a hist

### U61__audit — 43 findings (3 critical, 11 major, 23 minor, 6 enhancement) · verifier pending

- **U61__audit-025** [critical, conf 92, L3] `PhysProof/Validation/QuantumGravity/MyrheimMeyerTest.lean:481 mmRatio (and every value der`  
  The file defines `mmRatio d = d!*(d-2)! / (4*(2d-2)!)` and calls it 'the Meyer (1988) Myrheim-Meyer chain-abundance dimension estimator ... f(d) = <C_  
  ↳ fix: L3. Replace `mmRatio` with the correct closed form. Over Q, f(d) for even d is rational: f(d) = d! * (d/2 - 1)! / (4 * (3d/2 - 1)!) -- e.g. f(2)=1/4, 
- **U61__audit-028** [critical, conf 95, L3] `PhysProof/Validation/QuantumGravity/MyrheimMeyerHighDimTest.lean:233 mm_ratio_dim5, :246 m`  
  All three high-dimensional benchmark values published by this file are wrong, by factors of 4.8, 7.5 and 11.7. The file evaluates MyrheimMeyerTest.lea  
  ↳ fix: L3, blocked behind and moving with the U61__audit-025 fix to `mmRatio`. Re-key mm_ratio_dim5.value to 64/3003, dim6 to 1/112, dim7 to 512/138567; re-k
- **U61__audit-029** [critical, conf 93, L3] `PhysProof/Validation/QuantumGravity/MyrheimMeyerHighDimTest.lean:696-703 (mm_window_exclud`  
  The two-estimator reconciliation that keeps the wrong closed form alive is itself false, and it is stated in the imperative voice of a settled convent  
  ↳ fix: L3, same commit as U61__audit-025/-028. Delete the convention-split prose in all three places (MyrheimMeyerTest.lean:468-479 section note and :495-503
- **U61__audit-005** [major, conf 88, L3] `PhysProof/Validation/QuantumGravity/BenincasaDowkerTest.lean:216 bd_2d_coeff_c2 (and :51-6`  
  The benchmark entry publishes C_2 = 8 for the 2-D Benincasa-Dowker coefficient, sourced to 'Benincasa & Dowker, Phys. Rev. Lett. 104, 181301 (2010), T  
  ↳ fix: L3 (statement/data change): correct `bdCoefficient2d 2` from 8 to 4 in PhysProof/Foundations/Pregeometry/BenincasaDowkerAction.lean:161 and correspond
- **U61__audit-006** [major, conf 93, L1] `PhysProof/Validation/QuantumGravity/BenincasaDowkerTest.lean:8 (@dashboard relevance), :34`  
  Every coefficient node cites 'Benincasa & Dowker, Phys. Rev. Lett. 104, 181301 (2010), Table I' as the source of C_0 = 2, C_1 = -8, C_2 = 8. The cited  
  ↳ fix: Replace every 'Table I' locator with 'eq. (13)' (the 2-d action) / 'eq. (2)' (the 4-d d'Alembertian), in this file and in BenincasaDowkerAction.lean:1
- **U61__audit-007** [major, conf 86, L1] `PhysProof/Validation/QuantumGravity/BenincasaDowkerTest.lean:141 (NARRATIVE) and :65-77 (@`  
  The NARRATIVE asserts the file 'certifies that PhysProof's formal Benincasa-Dowker action ... carries the same numeric content as the original Beninca  
  ↳ fix: Rewrite the NARRATIVE and the @experiment reference to say the 6 is the value of PhysProof's OWN reflexive/binomial-subset formalisation of the BD act
- **U61__audit-008** [major, conf 90, L3] `PhysProof/Validation/QuantumGravity/BoussoBoundTest.lean:255 smbh_entropy_dominance_fracti`  
  The benchmark publishes the SMBH share of observable-universe entropy as 0.993 +- 0.005, sourced to 'Egan & Lineweaver, ApJ 710, 1825 (2010) table 1'.  
  ↳ fix: L3 statement/data change: either correct the value to the Table-1-derived share (e.g. value := 1 - 2/10^7 with an uncertainty covering the tabulated e
- **U61__audit-012** [major, conf 95, L1] `PhysProof/Validation/QuantumGravity/GravEntanglementTest.lean:9 (@dashboard desc)`  
  The @dashboard `desc` attributes the 2025 Nature paper to 'Doener-Grossardt': 'A 2025 Nature result (Doener-Grossardt / "Classical theories of gravity  
  ↳ fix: Replace 'Doener-Grossardt' with 'Aziz & Howl' in the @dashboard desc, and add the author names to the REFERENCES entry (which currently gives the titl
- **U61__audit-014** [major, conf 88, L3] `PhysProof/Validation/QuantumGravity/GravitonDispersionTest.lean:15 (@dashboard links), :12`  
  The graviton-mass node cites DOI 10.1103/PhysRevD.103.122002 under the title 'Tests of General Relativity with GWTC-3'. That DOI is the GWTC-**2** pap  
  ↳ fix: Point the citation at the paper the number came from: doi 10.1103/PhysRevD.109.022001, 'Tests of general relativity with GWTC-3', PRD 109, 022001 (202
- **U61__audit-022** [major, conf 86, L3] `PhysProof/Validation/QuantumGravity/LorentzViolationGRBTest.lean:344 (TestablePrediction E`  
  The E_QG node encodes a LOWER bound (E_QG >= 12 x 10^18 GeV) as `value := 12, uncertainty := 0` -- a singleton {12} -- and pairs it with `theoreticalB  
  ↳ fix: Set `theoreticalBound := Set.Icc 12 1000` so the band IS the allowed region and a sub-Planckian E_QG breaks the consistency theorem (the upper edge st
- **U61__audit-030** [major, conf 94, L1] `PhysProof/Validation/QuantumGravity/MyrheimMeyerHighDimTest.lean:16 (@dashboard links, thi`  
  Four distinct citation defects in one file. (a) The @dashboard link 'Eichhorn Mizera Surya 2017: Manifold Properties from Causal Sets using Chains | h  
  ↳ fix: L1 (docstring/metadata only). (a) Relabel the link 'Kambor & Nomaan 2020' or replace with the intended Eichhorn-Mizera-Surya 2017 paper (arXiv:1703.08
- **U61__audit-034** [major, conf 93, L1] `PhysProof/Validation/QuantumGravity/SpinNetworkTest.lean:332-348 (the honest-negation sect`  
  The section note states a guard that does not exist. It says 'nothing guarded the numerics that consume gamma ~ 0.2375 downstream (e.g. LoopQuantumCos  
  ↳ fix: L1 for the prose (state that the locks are local to this file's own Measurement and name LoopQuantumCosmologyBounceTest's `lqc_area_gap_matches_derive
- **U61__audit-035** [major, conf 94, L1] `PhysProof/Validation/QuantumGravity/LoopQuantumCosmologyBounceTest.lean:388 lqc_area_gap_m`  
  The docstring's flip test claims the theorem is 'fatal to a digit slip in the 517/100 literal, to band re-centering, and to any gamma re-keying'. The   
  ↳ fix: L1, ~2 lines. Restate as `4 * Real.sqrt 3 * Real.pi * ((immirzi_meissner_2004.value : R)) in Set.Icc ...` and open the proof with `rw [immirzi_meissne
- **U61__audit-036** [major, conf 92, L2] `PhysProof/Validation/QuantumGravity/SpinNetworkTest.lean:244 lqg_barbero_immirzi_parameter`  
  The Barbero-Immirzi parameter is published as TWO independent Measurement records in the same directory, from the same source (Meissner 2004) with the  
  ↳ fix: L2. Keep `immirzi_meissner_2004` as the single published gamma benchmark; demote `lqg_barbero_immirzi_parameter` to a non-@experiment local constant (

### U61__empirical — 13 findings (1 critical, 5 major, 6 minor, 1 enhancement) · verifier pending

- **U61__empirical-004** [critical, conf 95, L3] `PhysProof/Validation/QuantumGravity/MyrheimMeyerTest.lean:215-231 (mm_ratio_dim4), :233-25`  
  The 'Meyer 1988 chain-abundance normalization' f(d) = d!(d-2)!/(4(2d-2)!) that backs f(3)=1/16, f(4)=1/60, f(5)=1/224, f(6)=1/840, f(7)=1/3168 is not   
  ↳ fix: L3 (published literals, statement change). Replace mmRatio with the genuine MM ordering-fraction closed form (rational for even d: f(4)=1/20, f(6)=Gam
- **U61__empirical-001** [major, conf 90, L3] `PhysProof/Validation/QuantumGravity/BenincasaDowkerTest.lean:189-256 (bd_2d_coeff_c0/c1/c2`  
  The four benchmark records assert that the 2D Benincasa-Dowker coefficients are C_0=2, C_1=-8, C_2=8 'from Benincasa & Dowker (2010), Table I' and tha  
  ↳ fix: L3 (statement change to published literals). Correct bdCoefficient2d to the BD/Sorkin 2D vector — separate the per-element term (alpha_2 = 2, or 1 in 
- **U61__empirical-002** [major, conf 85, L3] `PhysProof/Validation/QuantumGravity/BoussoBoundTest.lean:258-266 (smbh_entropy_dominance_f`  
  The record encodes the SMBH fraction of the observable-universe entropy as 0.993 +- 0.005, attributed to Egan & Lineweaver 2010 Table 1 ('~99.3%'). Th  
  ↳ fix: L3 (published literal + YAML). Re-state the record from the source: value 1 - 2e-7 is not a convenient rational, so either (a) encode the COMPLEMENT l
- **U61__empirical-005** [major, conf 90, L3] `PhysProof/Validation/QuantumGravity/LoopQuantumCosmologyBounceTest.lean:115-123 (@experime`  
  The record attributes rho_c/rho_Pl = 0.41 +- 0.01 to Ashtekar-Pawlowski-Singh, PRL 96, 141301 (2006) ('central value from APS 2006'; REFERENCES: 'quan  
  ↳ fix: L1/L3 boundary (YAML/docstring attribution only, no literal change): re-attribute the 0.41 record to Ashtekar & Singh CQG 28, 213001 (2011) eq. (3.26)
- **U61__empirical-006** [major, conf 90, L3] `PhysProof/Validation/QuantumGravity/LorentzViolationGRBTest.lean:81-93 (@experiment eqg_lo`  
  The linear-LIV bound is encoded as E_QG = 1.2e19 GeV ('~ Planck mass') with source 'GRB 221009A linear-LIV constraint (2023-2025)' and DOI 10.1126/sci  
  ↳ fix: L3 (published literal + lock RHS). Re-key eqg_lower_bound_linear to value := 122 (or 120) x10^18 GeV, source 'LHAASO Collaboration, PRL 133, 071501 (2
- **U61__empirical-007** [major, conf 75, L3] `PhysProof/Validation/QuantumGravity/GravitonDispersionTest.lean:42-53 (@experiment gravito`  
  The record encodes the LVK graviton-mass 90% bound as 1.3e-23 eV/c^2 (allowed region [0,1.3]) citing 'Tests of General Relativity with GWTC-3' but wit  
  ↳ fix: L3 (published literal + band). Re-key to the published GWTC-3 bound: value := 121/100, uncertainty := 121/100 (interval [0, 2.42]), source 'Abbott et 

### U62__audit — 16 findings (5 major, 9 minor, 2 enhancement) · verifier pending

- **U62__audit-001** [major, conf 95, L1] `PhysProof/Validation/QuantumInfo/QuantumAlgorithmBenchmarksTest.lean:309-317 (def magic_st`  
  The Ye et al. 2023 magic-state benchmark node cites a journal, volume, pages and DOI that all belong to a DIFFERENT paper. The file records source :=   
  ↳ fix: Correct all five sites to 'Ye et al., Phys. Rev. Lett. 131, 210603 (2023)' with doi '10.1103/PhysRevLett.131.210603'. Do NOT change any Lean statement
- **U62__audit-002** [major, conf 88, L3] `PhysProof/Validation/QuantumInfo/HOMDipTest.lean:186-196 (def hom_dip_on_chip_modern); als`  
  The modern on-chip HOM benchmark datum (V = 0.99 +- 0.01) is sourced to 'Lang et al., Optics Express 30, 26 (2022)' with doi := "10.1364/OE.462442". T  
  ↳ fix: Do not silently patch the DOI. Either (a) identify the real source for a ~0.99 on-chip HOM visibility and re-encode source/doi/year/volume plus the va
- **U62__audit-003** [major, conf 92, L1] `PhysProof/Validation/QuantumInfo/HBTCoherenceTest.lean:426-428 (def g2ofDist); consumed at`  
  g2ofDist takes an arbitrary p : ℕ → ℝ with NO normalization hypothesis, yet its value is not invariant under rescaling p: the numerator is linear in p  
  ↳ fix: Add three normalization lemmas next to the existing HasSum facts, each 3-8 lines from material already in the proofs: geometric_normalized : 0<x → x<1
- **U62__audit-005** [major, conf 90, L1] `PhysProof/Validation/QuantumInfo/TeleportationTest.lean:203-212 (def sycamore_xeb); the co`  
  sycamore_xeb encodes value := 2/1000, uncertainty := 1/10000, i.e. F_XEB = 0.0020 ± 0.0001, whose 1σ interval is [0.0019, 0.0021]. The file's own Syca  
  ↳ fix: Re-encode sycamore_xeb as value := 224/100000, uncertainty := 21/100000, and update the @experiment YAML to match. sycamoreXebTest_consistent survives
- **U62__audit-009** [major, conf 93, L1] `PhysProof/Validation/QuantumInfo/QuantumAlgorithmBenchmarksTest.lean:452-471 (theorem grov`  
  The theorem's statement is `¬ (grover_3qubit_iterations.consistentWith (Set.Icc (0:ℝ) 1))`, i.e. exactly `2 ∉ [0,1]` for a zero-uncertainty literal —   
  ↳ fix: Rewrite the docstring to state only what is proved: the recorded optimal-count datum 2 is incompatible with any theory whose predicted 3-qubit Grover 

### U62__empirical — 15 findings (8 major, 3 minor, 4 enhancement) · verifier pending

- **U62__empirical-001** [major, conf 92, L3] `PhysProof/Validation/QuantumInfo/TeleportationTest.lean:192-200 (def sycamore_xeb) + YAML `  
  The Sycamore XEB Measurement encodes 0.002 ± 0.0001, a number that appears in no source: Arute et al. 2019 report F_XEB = (2.24 ± 0.21)×10⁻³ for the 5  
  ↳ fix: Set value := 224/100000 and uncertainty := 21/100000 (paper values); the consistency proof sycamoreXebTest_consistent still closes ([0.00203,0.00245] 
- **U62__empirical-002** [major, conf 88, L3] `PhysProof/Validation/QuantumInfo/SuperDenseCodingTest.lean:210-218 (def barreiro_2008_sdc_`  
  The Barreiro 2008 capacity is encoded as 1.63 ± 0.02, but the file's own @dashboard relevance (:10), module doc (:119) and REFERENCES (:187) quote the  
  ↳ fix: Encode value := 1630/1000, uncertainty := 6/1000 (the published 1σ); every downstream theorem (barreiro2008SDCTest_consistent, barreiro_long_chain_str
- **U62__empirical-003** [major, conf 85, L3] `PhysProof/Validation/QuantumInfo/HBTCoherenceTest.lean:249-257 (def beveratos_2002_nv_g2_z`  
  (a) Citation mismatch: PRL 89, 187901 (2002) is Beveratos, Brouri, Gacoin, Villing, Poizat & Grangier, 'Single photon quantum cryptography'; the title  
  ↳ fix: Correct the title/authors at :152-154, :190 and the docstring :243-248 to 'Single photon quantum cryptography'. For the uncertainty: either cite a sou
- **U62__empirical-006** [major, conf 92, L3] `PhysProof/Validation/QuantumInfo/QuantumAlgorithmBenchmarksTest.lean:250-267 (def grover_3`  
  The file states that Figgatt et al. (Nat. Commun. 8, 1918 (2017)) 'executes exactly 2 oracle queries ... hitting the theoretical optimum of 2 iteratio  
  ↳ fix: Keep the derived theorem grover_3qubit_iterations_matches_derived (it is correct mathematics), but relabel the record as a theoretical constant (sourc
- **U62__empirical-007** [major, conf 85, L3] `PhysProof/Validation/QuantumInfo/QuantumAlgorithmBenchmarksTest.lean:271-289 (def heisenbe`  
  The record encodes a 'scaling exponent η = 0.85 ± 0.04' attributed to Higgins et al., Nature 450, 393 (2007). No such exponent appears in the paper: i  
  ↳ fix: Replace the invented exponent with a quantity the paper states, e.g. the overhead factor 1.56 (Δφ·N/π) tested against the band [1, ∞) with the Heisenb
- **U62__empirical-008** [major, conf 90, L3] `PhysProof/Validation/QuantumInfo/QuantumAlgorithmBenchmarksTest.lean:293-315 (def magic_st`  
  The record encodes 'input fidelity F = 0.95 ± 0.01' from Ye et al., Nature 616, 56 (2023) with lab 'Google Quantum AI / UCSB'. The paper (Ye, He, Huan  
  ↳ fix: Encode the paper's headline value (0.8771 ± 0.0009 for the 15-to-1-relevant state, or the 0.8983 ± 0.0002 average) — both still satisfy magicStateFide
- **U62__empirical-009** [major, conf 85, L3] `PhysProof/Validation/QuantumInfo/HOMDipTest.lean:188-201 (def hom_dip_on_chip_modern), :15`  
  The modern HOM record (0.99 ± 0.01, 'Lang et al., Optics Express 30, 26 (2022), doi 10.1364/OE.462442, NIST/NTU') cites a DOI that does not resolve: C  
  ↳ fix: Replace with a real, checkable high-visibility HOM source (e.g. an on-chip or bulk HOM result with V ≥ 0.99 and stated uncertainty, verified by DOI) o
- **U62__empirical-010** [major, conf 70, L3] `PhysProof/Validation/QuantumInfo/MerminGHZTest.lean:194-202 (def mermin_ghz_pan_2000), :29`  
  The record encodes M = 2.83 ± 0.09 as the value 'measured' by Pan et al., Nature 403, 515 (2000). The experiment reported correlation fractions (0.85   
  ↳ fix: Encode what the source states: either the average visibility 0.71 ± 0.04 against the derived thresholds (LHV 0.5, quantum 1) or M = 2.84 ± 0.16 with t

### U63__audit — 22 findings (5 major, 13 minor, 4 enhancement) · verifier pending

- **U63__audit-001** [major, conf 92, L2] `PhysProof/Wheeler/Architecture.lean:222-235 (NetworkMachine.LocalUpdates) and :238 (Networ`  
  `NetworkMachine.LocalUpdates` names *locality* but defines *total independence*: `M.update i s` may depend on the configuration only through coordinat  
  ↳ fix: Do NOT weaken anything. (a) Rename `LocalUpdates` -> `IndependentUpdates` (or `SelfReadingUpdates`) and correct the two docstrings so they no longer c
- **U63__audit-002** [major, conf 98, L1] `PhysProof/Wheeler/Thermodynamics.lean:106-110 (module docstring) and :140-145 (guard block`  
  Thermodynamics.lean's module docstring asserts of `wheeler_finite_energy_bounds_orthogonalization_time`: 'running `#print axioms` on it shows the ML a  
  ↳ fix: Correct both comments to name both axioms. Follow the sibling convention already used at PhysProof/Validation/QuantumSpeedLimitDatumTest.lean:145-152 
- **U63__audit-003** [major, conf 88, L1] `PhysProof/Wheeler/Thermodynamics.lean:118-135 (wheeler_finite_energy_bounds_orthogonalizat`  
  The Wheeler subtree's only empirically-loaded result -- the metaphor-7 'refutation' -- is universally quantified over `OrthogonalizingEvolution`, a st  
  ↳ fix: Do not weaken the statements. Add to the module docstring the honest witness-depth note that the carrier is currently uninhabited (per docs/WITNESS-DE
- **U63__audit-011** [major, conf 85, L1] `PhysProof/Wheeler/Basic.lean:99-102 (hasKernel) + PhysProof/Wheeler/Catalogue.lean:8,20,14`  
  `hasKernel` is defined in Basic.lean as 'a NEW, sorry-free theorem in this subtree captures a genuine mathematical kernel', and the Catalogue advertis  
  ↳ fix: Do not delete anything (the charter keeps in-house statements) and do not touch the type signatures. Either (a) add a fifth `FormalStatus` constructor
- **U63__audit-021** [major, conf 96, L1] `PhysProof/Wheeler/Basic.lean:9,10,22,52 and the `ref:`/prose lines of all eight files (Arc`  
  All eight files in the subtree attribute the 48-item list to Wheeler -- `ref: Wheeler (c.1980), "The Universe as a Computer: Possible Meanings of the   
  ↳ fix: Propagate the correction the project already made. In each file's `@dashboard` block set `ref:` to 'P. M. Gunkel (catalogued creator), "Universe as a 

### toolchain-and-deps__audit — 10 findings (1 critical, 3 major, 5 minor, 1 enhancement) · verifier pending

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

### published-counts__audit — 11 findings (5 major, 5 minor, 1 enhancement) · verifier pending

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
