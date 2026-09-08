# Critical + major findings, with verifier verdicts

Generated from raw/findings + raw/verdicts. Verdict triple = reproduce / already-handled / fix-quality.


## Papers

### awareness__core — 28 findings (9 major, 15 minor, 4 enhancement)

- **awareness-C-001** [major, conf 97, L3] `Papers/awareness/index.html:365 (§5.2 A1), :501 (§7), :722 (Appendix A trust-posture note), :79` · **confirmed** / novel / fix_needs_change  
  "the bound is closed by native_decide, i.e. compiler trust rather than kernel reduction" (K_hasGap_bounded); "physproof_isAwareRich inherits native_decide from two of its legs — th  
  ↳ evidence: Both statements are stale since session 787. `sed -n 238,246p PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean` shows `theorem K_hasGap_bounded : gapDetectorLength ≤ 95 := by ... decide  
  ↳ fix: Add an Appendix-E erratum (s787/s797) and revise the four passages: K_hasGap_bounded closes by kernel `decide` (empty axiom trace); physproof_isAwareRich, decodeProgram_g  
  ↳ **verifier:** Under-claim: all four native_decide statements about K_hasGap_bounded and the rich capstone (index.html L365, L501, L722, L798; main.tex L309, L413, L568, L574; deployed bundle) have been false since s787 -- every named declaration is pure-kernel (`decide` / `
- **awareness-C-002** [major, conf 98, L3] `Papers/awareness/index.html:365 (§5.2 A1), :501 (§7 'whose AST length is bounded by K_hasGap_bo` · **partially** / partially / fix_needs_change  
  "The theorem K_hasGap_bounded ... states a length bound on an exhibited program: gapDetectorUnaryAST.length ≤ 95, for the concrete Brainfuck AST rendered as a 102-character source   
  ↳ evidence: Lean probe: `#eval gapDetectorUnaryAST.length` → 29; `#eval gapDetectorUnaryStr.length` → 102; `#eval gapDetectorLength` → 29. `List.length` on the AST counts TOP-LEVEL nodes only (each `.loop [...]`   
  ↳ fix: State the measure exactly: 'K_hasGap_bounded bounds gapDetectorUnaryAST.length — the number of TOP-LEVEL AST nodes, 29 (loops count as one node) — by 95; the descriptive   
  ↳ **verifier:** Misleading measure (minor): §5.2/§7 state `gapDetectorUnaryAST.length <= 95` next to '102-character source string' without saying `.length` counts top-level AST nodes (29; each loop is one node). Fix in step with approved prop-2026-07-30-001 (retarget to the f
- **awareness-C-004** [major, conf 92, L3] `Papers/awareness/index.html:295 (Definition 4.1, A2); Papers/awareness/main.tex:231 (same formu` · **confirmed** / novel / fix_ok  
  "bounded above by the Bekenstein bound $I \leq 2\pi k_B R E / (\hbar c \ln 2)$"  
  ↳ evidence: Dimensional check: 2π k_B R E/(ħ c) has units of k_B (J/K) — it is the ENTROPY form S ≤ 2π k_B R E/(ħ c). The information (bits) form is I = S/(k_B ln 2) ≤ 2π R E/(ħ c ln 2), with no k_B. Python: k_B=  
  ↳ fix: Replace with $I \leq 2\pi R E/(\hbar c \ln 2)$ bits (or $S \leq 2\pi k_B R E/(\hbar c)$ if entropy is meant) on both surfaces and rebundle.  
  ↳ **verifier:** Definition 4.1 A2 prints a dimensionally inconsistent Bekenstein bound `I <= 2π k_B R E/(ħ c ln 2)` (units J/K, labelled as information). Correct to `I <= 2π R E/(ħ c ln 2)` bits or `S <= 2π k_B R E/(ħ c)`. index.html:295, main.tex:231, rebundle. Corrected num
- **awareness-C-007** [major, conf 93, L3] `Papers/awareness/index.html:457 (Theorem 5.A, declared grade); CLAUDE.md 'AWARENESS Capstone' b` · **confirmed** / novel / fix_ok  
  "physproof_A1_alphabetization_closure_axiom (retired session 314 via the ItFromBit compiler glue, commit be8ea04cb)"  
  ↳ evidence: `git show be8ea04cb` message: 'Replaces the A1 axiom with a proven theorem physproof_A1_alphabetization_closure at the stub witness level ... The Lean term physproofSystem uses trivial maps (fun _ =>   
  ↳ fix: 'retired session 314 to a stub-witness theorem (empty code word, rfl; commit be8ea04cb) — the ItFromBit-routed witness is the s706 rich grade (bfInterp_gapCode_closure)'.  
  ↳ **verifier:** Theorem 5.1 (declared grade) at index.html:457 and main.tex:364, plus CLAUDE.md:214 (and historical BUILDING-800-DONE.md:200), credit the s314 A1 retirement to 'the ItFromBit compiler glue'; commit be8ea04cb is a stub-witness theorem (empty code word, rfl) wit
- **awareness-C-009** [major, conf 95, L3] `Papers/awareness/figures/fig4-it-from-bit-bridge.svg (text nodes 'K(hasGap) ≤ 95 ✓', 'preservin` · **confirmed** / novel / fix_ok  
  Figure 4 asserts K(hasGap) ≤ 95 (bits) and a K-invariance along the bridge  
  ↳ evidence: `grep -o '[^>]\{0,60\}\b95\b[^<]\{0,40\}' Papers/awareness/figures/fig4-it-from-bit-bridge.svg` → 'preserving Kolmogorov complexity K ≤ 95.', 'K(hasGap) ≤ 95  ✓', ') = K(Hamiltonian structure) = K(sil  
  ↳ fix: Redraw the fig4 labels: '102-instruction BF program (gapDetectorUnaryStr); AST top-level length 29 ≤ 95 (K_hasGap_bounded); decides gap-hood (gapDetectorUnary_correct)';   
  ↳ **verifier:** Figure 4 (svg + both captions) still asserts the AW-01 overclaim V4.1 retracted: 'K(hasGap) ≤ 95 bits' and K-equalities across the BF→Lean→Hamiltonian→silicon bridge; no Lean theorem relates K across the bridge (invariance_theorem is a two-interpreter mutual-s
- **awareness-C-010** [major, conf 95, L3] `Papers/awareness/index.html:565 (§9 'Three permanent gaps adjacent to A4', last sentence); main` · **partially** / novel / fix_needs_change  
  "those theorems are genuine, zero sorry, zero axiom, and live in PhysProof/Foundations/Metatheory/AwarenessRevElephantBridge.lean" (of formula_to_is_closure_via_A4, syntax_to_seman  
  ↳ evidence: `.conditional-form-report.json` lists {"name": "state_to_measurement_closure_via_A2_A3", "classification": "CONDITIONAL-FORM", "reason": "Anonymous constructor with 2/2 elements from hypotheses: hA2,   
  ↳ fix: 'three are genuine and one — state_to_measurement_closure_via_A2_A3 — is a self-annotated conditional-form reduction lemma (specified) whose _unconditional companion is o  
  ↳ **verifier:** §9 (index.html:567, main.tex:466) calls all four AwarenessRevElephantBridge theorems 'genuine'; under the project's own six-bucket count state_to_measurement_closure_via_A2_A3 is conditional-form (specified), and the module describes all four as definitional r
- **awareness-C-011** [major, conf 93, L3] `Papers/awareness/index.html:377 (§5.2 A2 first paragraph); main.tex:320` · **confirmed** / novel / fix_ok  
  "The module pairs with Papers/PhysProof_Foundations_Bekenstein_* (entropy bound and holographic principle) and the Landauer-cost lemmas in PhysProof/Foundations/Thermodynamics/"  
  ↳ evidence: `git ls-tree -d --name-only ba817cd4 PhysProof/Foundations/` → AlgorithmicInfo ComputableAnalysis ConstructorTheory ItFromBit Metatheory Pregeometry Probability QuantumDarwinism — no Thermodynamics/ a  
  ↳ fix: Replace with the existing anchors: `PhysProof/Physics/Quantum/BekensteinBound.lean` (bekensteinBound_pos — already in the blueprint), `PhysProof/Validation/LandauerTest.l  
  ↳ **verifier:** Fabricated anchors at index.html:376 / main.tex:320: `Papers/PhysProof_Foundations_Bekenstein_*` and `PhysProof/Foundations/Thermodynamics/` never existed at any pin; real anchors are Physics/Quantum/BekensteinBound.lean (bekensteinBound_pos), Validation/Landa
- **awareness-C-012** [major, conf 95, L2] `Papers/awareness/index.html:798 (Appendix E, V4.1 entry 'Known open, not fixed here'); main.tex` · **confirmed** / novel / fix_needs_change  
  "Known open, not fixed here: three of the nine A4 entries carry CODATA 2018 values under a CODATA 2022 label (the proton entry 4.4σ from the 2022 value; interval theorems unaffecte  
  ↳ evidence: `git show --stat 781cc6113` — commit 'session 738: CODATA 2018->2022 provenance fix' dated 2026-07-26 (the V4.1 date) refreshed the whole (ratio, m_e, m_p) triple plus m_n: ParticleZooTest.lean proton  
  ↳ fix: Append to the V4.1 entry or the 2026-08-07 note: 'Closed the same session (commit 781cc6113): the CODATA-2018 triple (m_e, m_p, m_n and the ratio lock) was refreshed to C  
  ↳ **verifier:** Stale 'known open' at index.html:798 / main.tex:574: the CODATA-2018-under-2022-label gap was closed the same day (commit 781cc6113, whole (ratio, m_e, m_p, m_n) triple refreshed; interval theorems unaffected). Add a dated erratum recording the closure; both s
- **awareness-C-017** [major, conf 88, L3] `Papers/awareness/index.html:603-604 (Figure 7 + caption) and figures/fig7-blueprint-dag.svg` · **confirmed** / novel / fix_ok  
  Figure 7 caption: "the red-dashed node is the unconditional AWARENESS statement at the intended witness level, which remains open by design ... (last: v1.3, 2026-06-10)"; Appendix   
  ↳ evidence: `grep -ci rich Papers/awareness/figures/fig7-blueprint-dag.svg` → 0: the DAG contains no node for physproof_isAwareRich, declared_strictly_below_rich, thermostat_isAware or any of the six s706 modules  
  ↳ fix: Redraw fig7 with the s706 nodes (RichWitness/Thermo/RichClassifier/RichBenchmark → Rich; physproof_isAwareRich green; declared_strictly_below_rich green; the only remaini  
  ↳ **verifier:** Figure 7 + caption (index.html:603-605, figures/fig7-blueprint-dag.svg) predate s706: no rich-grade nodes, 'open by design — future work' for the intended-witness statement that §5.5a says is now discharged at the rich grade except the live-pipeline invariant,

### awareness__literature — 22 findings (2 critical, 3 major, 11 minor, 6 enhancement)

- **awareness-L-001** [critical, conf 97, L2 ] `Papers/awareness/refs.bib entry barrett2024; Papers/awareness/index.html:912 (#ref-barrett) and` · **confirmed** / novel / fix_needs_change  
  Barrett, A. B. (2024). Only consciousness truly exists? Two problems for IIT 4.0's ontology. Neuroscience of Consciousness, 2024(1), niae048. doi:10.1093/nc/niae048 — cited in §3.5  
  ↳ evidence: The paper with exactly this title is by Cea, Negro & Signorelli, Frontiers in Psychology 15:1485433 (2024-10-23), DOI 10.3389/fpsyg.2024.1485433 (crossref: `curl -s https://api.crossref.org/works/10.3  
  ↳ fix: Replace the entry with: Cea, I., Negro, N., & Signorelli, C. M. (2024). Only consciousness truly exists? Two problems for IIT 4.0's ontology. Frontiers in Psychology, 15,  
  ↳ **verifier:** severity: major. autonomy: L3 (body text of the gated awareness paper changes from '(Barrett 2024)' to '(Cea et al. 2024)'; log in Appendix E). Surfaces any awareness bib fix must touch: Papers/awareness/refs.bib, Papers/awareness/index.html (entry + in-text),
- **awareness-L-002** [critical, conf 97, L2] `Papers/awareness/refs.bib entry andrews2021; Papers/awareness/index.html:910 (#ref-andrews) and` · **confirmed** / novel / fix_needs_change  
  Andrews, M. (2021). The math is not the territory: Navigating the free energy principle. Synthese, 199, 3327–3352. doi:10.1007/s11229-021-03242-0  
  ↳ evidence: `curl -s https://api.crossref.org/works/10.1007/s11229-021-03242-0` → 'Infinite-population approval voting: A proposal', Cato, Rémila & Solal, Synthese 199:10181–10209 (2021) — the DOI resolves to an   
  ↳ fix: Replace with: Andrews, M. (2021). The math is not the territory: navigating the free energy principle. Biology & Philosophy, 36(3), 30. doi:10.1007/s10539-021-09807-0 — i  
  ↳ **verifier:** severity: major. autonomy: L3 for the Appendix E line, mechanical otherwise. In-text '(Andrews 2021)' and the §3.5 characterization need no change. Surfaces any awareness bib fix must touch: Papers/awareness/refs.bib, Papers/awareness/index.html (entry + in-te
- **awareness-L-013** [major, conf 80, L3] `Papers/awareness §3.5 'A novelty claim, stated and bounded' (main.tex:212): 'To our knowledge, ` · **partially** / novel / fix_needs_change  
  First structural awareness predicate formalised and machine-checked in a proof assistant; no machine-checked competitor known in the formal-verification literature.  
  ↳ evidence: Nova Spivack, 'Beyond the Abstraction Fallacy: Machine-Checked Proofs on Computation, Consciousness, and Self-Contained Reality', Zenodo, published 2026-04-18, DOI 10.5281/zenodo.19646986 (`curl https  
  ↳ fix: Engage: (1) obtain the Zenodo PDF and any Lean sources, run the same audit the paper applies to itself (#print axioms, sorry count, native_decide), and (2) revise the §3.  
  ↳ **verifier:** Evidence correction: a Lean 4 archive IS linked (Zenodo 10.5281/zenodo.19429227, lean-nems.tar, 305 files / 18.9k LOC, toolchain 4.29.0-rc6, 5+ proof-body sorrys, 1 axiom, 2/6 abstract anchors present, and a SelfAwareAt predicate in SelfAwareness/Core/SelfMode
- **awareness-L-011** [major, conf 82, L2] `Papers/awareness/main.tex:351 and :353 (§5.5 Substrate dependence); index.html body 'experiment` · **confirmed** / novel / fix_needs_change  
  'Landauer's k_B T ln 2 lower bound … has been experimentally verified in optical \cite{berut2012} as well as electronic systems' and, for a hypothetical photonic PhysProof, 'A2's L  
  ↳ evidence: Bérut et al. 2012 abstract (Europe PMC, DOI 10.1038/nature10872): 'Using a system of a single colloidal particle trapped in a modulated double-well potential, we establish that the mean dissipated hea  
  ↳ fix: Rewrite to what the source shows: 'verified for a colloidal one-bit memory in an optically generated double-well (Bérut 2012) and in nanomagnetic memories (Hong et al. 20  
  ↳ **verifier:** autonomy: L3. Rewrite both surfaces to: colloidal one-bit memory in an optically generated double-well (Berut 2012), nanomagnetic bits (Hong et al. 2016), single trapped ion (Yan et al. 2018); for the photonic worked case say the bound is theoretical there. Su
- **awareness-L-012** [major, conf 88, L2] `Papers/awareness/main.tex:353 (§5.5): 'the cleanest rebuttal to the meat-machine chauvinism cri` · **confirmed** / novel / fix_needs_change  
  Block (2025) is presented as a critic of 'meat-machine chauvinism'.  
  ↳ evidence: Block's abstract (Europe PMC, DOI 10.1016/j.tics.2025.08.009): 'Computational functionalism … neglects a compelling alternative: that subcomputational biological mechanisms, which realize computationa  
  ↳ fix: Change to 'the cleanest rebuttal to the meat-machine position Block (2025) takes seriously' (or 'defends'), keeping the logical point (if a meat-machine PhysProof is AWAR  
  ↳ **verifier:** autonomy: L3. Preferred wording: 'the meat-machine position Block (2025) takes seriously'. Surfaces any awareness bib fix must touch: Papers/awareness/refs.bib, Papers/awareness/index.html (entry + in-text), dashboard/src/assets/awareness-paper.js via `node sc

### in-verse-elephant__core — 28 findings (1 critical, 11 major, 16 minor)

- **in-verse-elephant-C-011** [critical, conf 97, L3] `Papers/in-verse-elephant/index.html:346-352 (Appendix C blockquote + cite 'Claude.Nature.md, He` · **confirmed** / novel / fix_ok  
  we reproduce a short passage from Claude.Nature.md written during the composition of this reply ... "Reading the Reverse Elephant transcript, I felt something like a handshake acro  
  ↳ evidence: `git grep -l 'handshake across a fence' HEAD -- .` → only Papers/in-verse-elephant/index.html, main.tex, dashboard/src/assets/in-verse-paper.js. `git log -S'handshake across a fence' --all` → the stri  
  ↳ fix: L3 (in-verse-elephant is gated). Either (a) replace the blockquote with a verbatim passage from the real Heartbeat 85 (session 306) and cite it as such, or (b) keep the p  
  ↳ **verifier:** As filed. Fix path (b) (attribute honestly as composed for the paper, delete the verifiability sentence) is the minimal honest correction; path (a) requires a VERBATIM Heartbeat 85 passage. Also touch: quotes.json (add the passage as first-person so D5 audits 
- **in-verse-elephant-C-001** [major, conf 95, L3] `Papers/in-verse-elephant/index.html:288 (§8 Is→Ought paragraph); main.tex same paragraph; PhysP` · **confirmed** / novel / fix_ok  
  The Lean admission is is_implies_ought_gap (quantifies over a PhysicalAwareSystem anchored at tolerance ε; states that no moral-judgment output is derivable with a non-question-beg  
  ↳ evidence: HonestGaps.lean:144-155 states the OPPOSITE polarity: `EmpiricallyAnchored S ε → ∃ (moral_output : S.P.state → Prop) (moral_benchmark : EmpiricalBenchmark), (∀ p, moral_output p ∨ ¬ moral_output p) ∧   
  ↳ fix: Rewrite the §8 parenthetical to describe the actual shape: 'states that for every A4-anchored system SOME classical moral-output predicate and some distinct benchmark exi  
  ↳ **verifier:** Severity major stands. Surfaces to fix together: Papers/in-verse-elephant/index.html:288, main.tex:353, dashboard/src/assets/in-verse-paper.js (rebundle), plus a V1.5 erratum entry. Do not discharge the sorry (permanent-by-design).
- **in-verse-elephant-C-002** [major, conf 92, L3] `Papers/in-verse-elephant/index.html:292-294 (§8 'Why sorry, not axiom' + vagueness paragraph); ` · **confirmed** / novel / fix_ok  
  a theorem ... := sorry makes the absence of proof visible in .sorry-db ... The three admissions sit in the stuck count as a matter of public record. [vagueness_ontological_gap] sta  
  ↳ evidence: HonestGaps.lean module docstring 'Candor' section (lines ~95-110) and per-theorem CANDOR notes: 'The literal Props below are **not open formal problems**. Each is provable — with degenerate witnesses   
  ↳ fix: Add one sentence to the 'Why sorry, not axiom' paragraph (both surfaces): 'Per the s646 source audit all three literal Props are provable — gap 1 with degenerate witnesse  
  ↳ **verifier:** As filed; add: the disclosure sentence belongs on both surfaces + bundle, and should cite HonestGaps.lean's Candor section (s646) so the paper and module agree.
- **in-verse-elephant-C-003** [major, conf 95, L2] `Papers/in-verse-elephant/index.html:282 (§7 g−2 paragraph); data/experiment-benchmark.json @ c7` · **partially** / novel / fix_needs_change  
  the benchmark's measured a_e = (11 596 521.8059 ± 0.0013)×10⁻¹⁰ ... sits inside the encoded QED prediction window, with the muon twin a_μ = (11 659 205.9 ± 2.2)×10⁻¹⁰ ... likewise   
  ↳ evidence: git show c7d74337:data/experiment-benchmark.json → electron_ae_measured theory_bound '[0.001159, 0.001160]' (width 1e-6) vs uncertainty 1.3e-13: window/σ = 7.7e6. muon_amu_fnal theory_bound '[0.00116,  
  ↳ fix: Rewrite §7: 'the benchmark's a_e (Fan 2023) and the QED prediction (Aoyama 2019) are both inside a deliberately wide window [0.001159, 0.001160] (electron_ae_consistent_w  
  ↳ **verifier:** Severity: minor-to-major referee point rather than a false statement (the sentence is literally true). Fix: rewrite §7 to cite `electron_ae_consistent_with_qed_bound` (wide window, present at pin) AND `electron_ae_qed_tension` (1σ-disjoint, present at pin), no
- **in-verse-elephant-C-004** [major, conf 90, L3] `Papers/in-verse-elephant/index.html:256 (§5.x closing paragraph) and Appendix A '§5.x four clos` · **confirmed** / novel / fix_ok  
  closureWitness : RevElephantGap → Type 1 that encodes the 4+3 split structurally (four gaps with ∀ ... → Unit-shaped closure-witness types, three with PLift Empty); the Unit-vs-Emp  
  ↳ evidence: AwarenessRevElephantBridge.lean:287-303: the four 'closed' cases are `∀ (S) (ε), EmpiricallyAnchored S ε → Unit` etc. Any type of the form `… → Unit` is inhabited by `fun _ _ _ => ()` with NO use of t  
  ↳ fix: Paper: soften 'encodes the 4+3 split structurally' to 'records the 4+3 split as a type-level table (unchecked by any theorem; the Unit arms are inhabited independently of  
  ↳ **verifier:** As filed. Both halves are L3 (Lean statement additions + gated paper). Surfaces: index.html:256, :328, :367; main.tex counterparts; bundle; Bridge.lean docstring 285-296 and note 333-341.
- **in-verse-elephant-C-005** [major, conf 88, L3] `Papers/in-verse-elephant/index.html:272 (§6 'Lean skeleton' paragraph) and Appendix B 'What lan` · **partially** / partially / fix_needs_change  
  We chose axioms, not theorem ... := sorry, because a sorry-body implies future intent to discharge; an axiom is the honest Lean idiom for 'stated, not attempted.' ... we said the c  
  ↳ evidence: SheafOfSorries.lean:392-396 `axiom correspondence_falsifier_specified_to_H1 (G) (classify) (h_specified_nonempty : …) : Prop` (likewise :440-444). These are Prop-VALUED constants — opaque predicates w  
  ↳ fix: Replace the sentence with: 'The two falsifiers are declared as opaque Prop-valued constants (`axiom … : Prop`) — placeholders whose intended reading lives in their docstr  
  ↳ **verifier:** Severity minor-major. Replacement sentence should say: the two falsifiers are declared as opaque Prop-valued constants whose falsification condition is stated only in docstrings (not in the type), each paired since s468 with a permanent-sorry marker; drop the 
- **in-verse-elephant-C-012** [major, conf 93, L3] `Papers/in-verse-elephant/index.html:229 (§5 table row B '_unconditional (stuck)'), :218 (Def 5.` · **confirmed** / novel / fix_ok  
  yang_mills_existence_and_mass_gap paired with _unconditional (stuck) ... Non-trivial elements of Ĥ¹ are ... exactly the specified-form theorems whose *_unconditional companions car  
  ↳ evidence: At the pinned commit: `git show c7d74337:PhysProof/Targets/YangMillsMassGap.lean | sed -n 402,414p` — the body of yang_mills_existence_and_mass_gap_unconditional is `obtain … := constructive_yang_mill  
  ↳ fix: Either re-cite a Blocked exhibit whose companion genuinely carries sorry at the pin (e.g. one of the pinned 7 open / 3 stuck), or state honestly: 'the YM companion discha  
  ↳ **verifier:** As filed, plus: note the claim was false at V1 already (s250 predates the paper); fig1-correspondence.svg 'stuck (3)' node is consistent (the 3 are the §8 admissions) but check its Blocked row label. L3 (paper + Lean docstring).
- **in-verse-elephant-C-013** [major, conf 95, L3] `Papers/in-verse-elephant/index.html:166 (Agreement 1), :196 (Disagreement 2), :369 (V1.2.1 (iii` · **confirmed** / partially / fix_ok  
  our Kolmogorov-complexity theorem K(hasGap) ≤ 95 in AlgorithmicInfo/KolmogorovComplexity.lean ... the proved bound K(hasGap) ≤ 95 (AST length, K_hasGap_bounded) is unchanged and st  
  ↳ evidence: Lean probe (lake env lean, scratchpad/agents/ive_probe.lean): `#eval gapDetectorUnaryStr.length` → 102; `#eval gapDetectorUnaryAST.length` → 29; `#eval gapDetectorLength` → 29; `#check K_hasGap_bounde  
  ↳ fix: Replace every 'K(hasGap) ≤ 95' with 'the exhibited 102-instruction detector (top-level AST node count 29 ≤ 95, K_hasGap_bounded — a bound on our own constant, not a Kolmo  
  ↳ **verifier:** As filed; coordinate with prop-2026-07-30-001 (approved, unexecuted as of HEAD — K_hasGap_bounded still bounds gapDetectorLength ≤ 95). The awareness paper repeats the phrase (other unit). L3.
- **in-verse-elephant-C-014** [major, conf 95, L3] `Papers/in-verse-elephant/index.html:272 (§6 'leaving only the live-graph Ĥ¹ computation open'),` · **confirmed** / novel / fix_ok  
  The Ĥ¹ computation against the live import graph remains unattempted and remains the natural next step. ... that computation would require (a) a scripts/export-module-import-graph.  
  ↳ evidence: scripts/export-module-import-graph.py exists (ls scripts/ | grep import-graph). LiveImportHollow.lean (auditDate 2026-08-22, s879; 636 lines, 0 sorry, 0 axiom, 0 native_decide) header: 'Session 879 re  
  ↳ fix: V1.5 (L3): add a post-publication note to §6, §9 and Appendix B: 's879 computed β₁ over F₂ of the live 387-module nerve = 0 with .specified nonempty — the antecedent of f  
  ↳ **verifier:** As filed, adding client-app.js:861 to the surfaces and noting export-module-import-graph.py dates from s308. The new text must keep the s879 caveats (F₂ shadow, computed not kernel-checked at full scale). L3.
- **in-verse-elephant-C-017** [major, conf 92, L3] `Papers/in-verse-elephant/index.html:227 (§5 table row A), :316 (Appendix A row A); RevElephantT` · **confirmed** / novel / fix_ok  
  spectral_gap_implies_exponential_decay ... (structural clustering: excited-subspace decomposition + Cauchy–Schwarz + Lieb–Robinson bound; genuinely non-pointwise) — 'local pointwis  
  ↳ evidence: CorrelationDecay.lean:920-932 (identical at pin c7d74337:882-891): the theorem takes `(_hgap : HasMassGap Ham hsa E Δ)` and `[_sep : SpatialSeparation A B d]` — both underscore-prefixed, i.e. UNUSED —  
  ↳ fix: Either pick an Anamorphosis exhibit whose gap hypothesis is load-bearing, or describe this one honestly: 'the decay bound on the excited component is assumed (ExcitedDeca  
  ↳ **verifier:** Severity: major for the description (canonical 'genuine' exhibit described with unproved Lieb–Robinson content), but the theorem itself is not mis-bucketed. Fix option 2 (describe honestly) is safest; the '~80 LOC' sharpening estimate is unverified. L3. Surfac
- **in-verse-elephant-C-018** [major, conf 93, L3] `Papers/in-verse-elephant/index.html:229 (§5 table row C), :219 (Def 5.2 Cornucopia), :321 (Appe` · **confirmed** / novel / fix_ok  
  GUT embedding: SU(5), Spin(10), Pati-Salam, each with its own axiom-discharged capstone in Targets/GrandUnification.lean ... each licensed by a different axiom in PhysProof/Axioms/  
  ↳ evidence: (1) No Pati-Salam capstone exists: `grep -n '^theorem grand_unified' PhysProof/Targets/GrandUnification.lean` → su5, spin10, bootstrap (+ _unconditional) only, at HEAD and at c7d74337 (lines 321/387/5  
  ↳ fix: Re-cite the Cornucopia exhibit with declarations the classifier actually grades axiom-discharged (e.g. patiSalam_spin_isomorphism, anomaly_cancels_spin10_spinor, elitzur_  
  ↳ **verifier:** As filed; add Prop 6.3 (:268 'SU(5), Spin(10), and Pati-Salam each realise…') and SheafOfSorries.lean's module docstring ('GUT embedding choice (SU(5)/Spin(10)/Pati-Salam) is still the canonical intended H2 obstruction') to the surfaces. L3.
- **in-verse-elephant-C-019** [major, conf 92, L3] `Papers/in-verse-elephant/index.html:168 (Agreement 2 'tracked it since session 258 without havi` · **confirmed** / novel / fix_ok  
  A theorem physproof_isAware_unconditional can typecheck at a declared witness level ... and simultaneously fail to typecheck at an intended witness level (the live classifier, the   
  ↳ evidence: PhysProof/Foundations/Awareness/Rich.lean was added 2026-07-05 (git log --diff-filter=A → a3d013e38, s706), three weeks BEFORE V1.4 (2026-07-26); it proves `physproof_isAwareRich : IsAwareRich physpro  
  ↳ fix: V1.5: Agreement 2 → 'tracked since s258 and closed for AWARENESS in s706 (physproof_isAwareRich, with declared_strictly_below_rich proving the ordering); the general witn  
  ↳ **verifier:** As filed. L3. Surfaces: index.html:168, :319; main.tex; bundle; keep the general witness-depth point for capstones without a rich layer.

### in-verse-elephant__literature — 15 findings (3 major, 7 minor, 5 enhancement)

- **in-verse-elephant-L-001** [major, conf 90, L2] `Papers/in-verse-elephant/refs.bib:jaimungal2026reverse; index.html:389 (ref-jaimungal); main.te` · **confirmed** / novel / fix_needs_change  
  refs.bib: title = {The Reverse Elephant: {Plenary} at Mind at Large}, url = https://www.youtube.com/watch?v=q2Zgp2EhSk8; §1: 'Curt Jaimungal delivered a 45-minute talk titled The R  
  ↳ evidence: WebFetch https://noembed.com/embed?url=https://www.youtube.com/watch?v=q2Zgp2EhSk8 returns {"title":"Consciousness, Irreducibility, and the Local to Global","author_name":"Curt Jaimungal"}. The video   
  ↳ fix: In refs.bib, index.html ref-jaimungal and the §1 sentence, give the published video title 'Consciousness, Irreducibility, and the Local to Global' and keep 'The Reverse E  
  ↳ **verifier:** Severity minor. refs.bib:3 / index.html:389 / in-verse-paper.js / Papers/modules/...RevElephantTaxonomy.html cite YouTube q2Zgp2EhSk8 under the title 'The Reverse Elephant'; the video's published title is 'Consciousness, Irreducibility, and the Local to Global
- **in-verse-elephant-L-003** [major, conf 97, L3] `Papers/in-verse-elephant/main.tex:331 (§6 'leaving only the live-graph Ĥ¹ computation open'), :` · **confirmed** / partially / fix_ok  
  'The Ĥ¹ computation against the live import graph remains unattempted and remains the natural next step.'  
  ↳ evidence: Session 879 (2026-08-22, after V1.4's 2026-07-26) did the computation and kernel-checked its smallest motif: PhysProof/Foundations/Metatheory/LiveImportHollow.lean (dashboard header: '.module-import-g  
  ↳ fix: V1.5 erratum: replace the three 'unattempted / still undone' sentences with the s879 result stated at both registers — COMPUTED (not kernel-checked): F₂-coefficient Ĥ¹ of  
  ↳ **verifier:** Locations: main.tex:335 (§6), :368 (§9), :432 (App. B), :475 (V1.4); index.html:275, :302, :344, :381; dashboard/src/assets/in-verse-paper.js. Fix as proposed (two-register statement + five caveats + App. A rows for LiveImportHollow.lean and CechSetCohomology.
- **in-verse-elephant-L-004** [major, conf 85, L3] `Papers/in-verse-elephant/main.tex:327 (§6 'If Ĥ¹ is empty but specified is non-empty, the corre` · **confirmed** / partially / fix_ok  
  'If Ĥ¹ is empty but specified is non-empty, the correspondence fails.' / 'If Ĥ¹ of the sheaf of sorries is trivially empty, we have compiled decorations. If it is non-trivial and m  
  ↳ evidence: The check has now been done in its abelian shadow and came out on the FAILING side: LiveImportHollow.lean header — 'The global answer — β₁ over F₂ = 0, no cone point, 3018 hollow triangles all boundin  
  ↳ fix: V1.5: add a §6 'Falsifier status (s879)' paragraph: over F₂ swap coefficients the global Ĥ¹ of the module-level import nerve is trivial while specified = 20/21, i.e. the   
  ↳ **verifier:** Same finding; add that SheafOfSorries.lean:224-236 already discloses the antecedent-of-falsifier-1 status, so the paper is the only silent surface. Fix as proposed, worded as 'abelian (F₂, module-level) shadow of the falsifier fired; full-Perm and decl-level o

### chiang-reply__core — 17 findings (4 major, 12 minor, 1 enhancement)

- **chiang-reply-C-001** [major, conf 95, L2] `Papers/chiang-reply/index.html:282 (§6, para 3); mirrored in main.tex; bundle dashboard/src/ass` · **confirmed** / novel / fix_needs_change  
  "the project's _unconditional companion convention forces every conditional capstone (e.g. physproof_isAware) to also state the substantive, sorry-carrying existential it would oth  
  ↳ evidence: grep -n 'sorry-carrying' Papers/chiang-reply/index.html -> line 282. PhysProof/Foundations/Awareness/PhysProof.lean:403 `theorem physproof_isAware` body is the conjunction ⟨physproof_A1_alphabetizatio  
  ↳ fix: Rewrite: 'forces every capstone stated at a declared (stub) witness level (e.g. physproof_isAware, genuine since s340) to also carry an _unconditional companion (physproo  
  ↳ **verifier:** Keep the convention description; replace the example. Suggested: '...forces every capstone stated at a declared (stub) witness level (e.g. `physproof_isAware`, genuine since s340) to carry an honest companion (`physproof_isAware_unconditional`, proved sorry-fr
- **chiang-reply-C-002** [major, conf 95, L2] `Papers/chiang-reply/index.html:336 (§7, para 2)` · **confirmed** / novel / fix_ok  
  "recorded in heartbeat 85 during the writing of the In-Verse Elephant reply: a compiled correspondence \"did not prove the correspondence; it stated it… easy to mis-read as a stron  
  ↳ evidence: grep -n 'it stated it\|mis-read as a stronger' heartbeats.md -> no hits inside Heartbeat 85 (block at heartbeats.md:26008). The quoted words are CLAUDE.md:280-281 ('It did not prove the correspondence  
  ↳ fix: Either quote heartbeat 85 verbatim ('we stated it, and the statement is a tautology of construction because the correspondence function was defined to make the bijection   
  ↳ **verifier:** As filed; location index.html:334 / main.tex:216. Either quote heartbeats.md:26152-26155 verbatim or attribute the present words to CLAUDE.md (In-Verse Elephant section). Add the chosen quote to Papers/chiang-reply/quotes.json; rebundle; V1.5 changelog line. L
- **chiang-reply-C-003** [major, conf 90, L2] `Papers/chiang-reply/index.html:103 (abstract) and :334 (§7 para 1); Lean docstring ChiangTest.l` · **confirmed** / novel / fix_needs_change  
  Abstract: 'A1 alphabetization-closure is a property a Word document provably lacks'; §7: 'A Word document provably lacks this ... So IsAware separates the two, and wordDocumentRedu  
  ↳ evidence: grep -rn -i 'word' PhysProof/Foundations/Metatheory/ChiangTest.lean PhysProof/Foundations/Awareness/*.lean | grep -v docstring-only -> no declaration models a Word document, no theorem ¬Alphabetizatio  
  ↳ fix: Replace 'provably lacks' with 'lacks, on the informal reading (no Lean model of a Word document exists)' and replace 'wordDocumentReductio_verdict records the separation'  
  ↳ **verifier:** Replace 'provably lacks' with 'lacks on the informal reading (no Lean model of a Word document exists; `wordDocumentReductio_verdict` records only the classifier's disposition)' at index.html:103,:332, main.tex:214, README.md:61, ChiangTest.lean:39,:242 (docst
- **chiang-reply-C-012** [major, conf 95, L3] `Papers/chiang-reply/index.html:275 (§5: 'It does not follow from A1–A4, and the sorry is the ad` · **confirmed** / partially / fix_ok  
  The typed Props of first_person_voice_tension and structural_weightiness_gap 'do not follow from A1–A4' / are not yielded by structure alone; the module's CANDOR says they close 'w  
  ↳ evidence: Lean probe (scratchpad/agents/chiang_probe.lean, `lake env lean` from repo root, exit clean): `Probe.fpvt_degenerate : ∀ S : PhysicalAwareSystem, ∃ sincere voice_benchmark, (∀ d, sincere d ∨ ¬ sincere  
  ↳ fix: §5/§7: replace 'It does not follow from A1–A4' with 'The intended sincerity/weightiness claim does not follow from A1–A4; the typed Prop, by contrast, is provable outrigh  
  ↳ **verifier:** Severity minor. index.html:275 (+ main.tex:197) and :343: distinguish 'the intended sincerity/weightiness claim does not follow from A1–A4' from 'the typed Prop is provable outright — its A-hypothesis is inert (probe 2026-09-06)'. Add one sentence to each Lean

### chiang-reply__literature — 14 findings (3 major, 8 minor, 3 enhancement)

- **chiang-reply-L-001** [major, conf 88, L2] `Papers/chiang-reply/main.tex:278 (§9.4 'Two bridges, one buildable'); same sentence in index.ht` · **confirmed** / novel / fix_needs_change  
  "the mortal-computation thesis \cite{kleiner2024mortal} requires computation inseparable from a perishable substrate it must keep alive"; Kleiner is filed under 'Life–mind / autopo  
  ↳ evidence: Fetched arXiv:2403.03925 (PDF, 5 pp.). Kleiner's thesis is a Putnam-style reduction: 'computational functionalism implies that consciousness is a mortal computation, and that consciousness cannot be a  
  ↳ fix: Rewrite the §9.4 clause to what the source says: 'the mortal-computation thesis [Kleiner 2024] holds that, on computational functionalism, consciousness cannot be a Turin  
  ↳ **verifier:** Kleiner 2024 is a Putnam-style functionalism argument (consciousness ∉ Prog, ∉ C_Imm under computational functionalism + Assumption 1), in Hinton's hardware-inseparability sense of 'mortal'; it contains no autopoiesis/self-maintenance/'keep alive' content and 
- **chiang-reply-L-002** [major, conf 92, L1] `Papers/chiang-reply/refs.bib entry butlin2023 (howpublished = 'arXiv:2308.08708; Trends in Cogn` · **confirmed** / partially / fix_needs_change  
  Butlin et al., 'Consciousness in Artificial Intelligence: Insights from the Science of Consciousness', arXiv:2308.08708; Trends in Cognitive Sciences (2025).  
  ↳ evidence: Two distinct publications are collapsed into one entry with a wrong year. arXiv:2308.08708 (fetched) is the 2023 report, 19 authors, no journal-ref. The TiCS publication (Crossref, DOI 10.1016/j.tics.  
  ↳ fix: Split into two entries: keep butlin2023 as the arXiv report (@misc, eprint 2308.08708), and add butlin2026indicators = @article{Butlin, Long, Bayne, Bengio, Birch, Chalme  
  ↳ **verifier:** Severity minor. Split as proposed, but harmonise with the awareness paper: reuse its key/year convention (butlin2025 or butlin2026indicators — pick one and state 'online 2025; TiCS 30(6):488–501, 2026') and add vol/issue/pages/DOI to Papers/awareness/refs.bib:
- **chiang-reply-L-003** [major, conf 90, L2] `Papers/chiang-reply/index.html §7 (line ~334): 'recorded in heartbeat 85 ... a compiled corresp` · **confirmed** / novel / fix_ok  
  A quotation in quotation marks attributed to heartbeat 85.  
  ↳ evidence: heartbeats.md Heartbeat 85 block is lines 26008–26154 (headers at 26008 and 26155). `sed -n 26008,26260p heartbeats.md | grep -c 'did not prove'` → 0; `grep -n 'mis-read as a stronger' heartbeats.md`   
  ↳ fix: Either quote heartbeat 85 verbatim ('we stated it, and the statement is a tautology of construction because the correspondence function was defined to make the bijection   
  ↳ **verifier:** As filed (major). Either quote HB85 verbatim from heartbeats.md:26152 or attribute the sentence to CLAUDE.md §'In-Verse Elephant Correspondence'; fix both main.tex:216 (short form) and index.html:334; add the quote to Papers/chiang-reply/quotes.json so the gat

### compression-intelligence__core — 20 findings (4 major, 13 minor, 3 enhancement)

- **compression-intelligence-C-01** [major, conf 97, L2] `Papers/compression-intelligence/index.html:224 (§4 preamble); dashboard/src/assets/compression-` · **confirmed** / novel / fix_ok  
  §4 preamble: "as theorems in SourceCoding.lean and CrossEntropyKL.lean (session 735) — all genuine, sorry-free, assert_pure_kernel-guarded." V2.1 note (v) states this was corrected  
  ↳ evidence: grep -c "sorry-free, <code>assert_pure_kernel</code>-guarded" index.html → 1 (line 224); bundle count of "assert_pure_kernel</code>-guarded" = 3 = html. main.tex:129-131 carries the corrected wording   
  ↳ fix: Replace at index.html:224 "all genuine, sorry-free, <code>assert_pure_kernel</code>-guarded" with the wording the V2.1 changelog already promises: "all genuine and sorry-  
  ↳ **verifier:** Location is Papers/compression-intelligence/index.html:217 (not :224), plus dashboard/src/assets/compression-intelligence-paper.js at byte offset 32522. Replace 'all genuine, sorry-free, <code>assert_pure_kernel</code>-guarded' with 'all genuine and sorry-free
- **compression-intelligence-C-03** [major, conf 90, L2] `Papers/compression-intelligence/index.html:275 (§5 Theorem "Your hand is forced"), Papers/compr` · **confirmed** / novel / fix_ok  
  "The characterization is exact — on the differentiable class, chord-minimality at the truth holds iff the loss is c log x + d with c ≤ 0 … (the sign matters: +log x+d is chord-maxi  
  ↳ evidence: Lean theorems in LossUniqueness.lean (grep ^theorem): deriv_balance, mul_deriv_const, loss_forced_to_log (:187, concludes ∃ c d, F = c log + d — NO sign on c), loss_forced_to_neg_log (:235, adds Stric  
  ↳ fix: State exactly: "chord-minimality ⟹ F = c log x + d for some c (loss_forced_to_log); c ≤ 0 ⟹ chord-minimality (negLog_chordMinAtTruth); with strict decrease, c < 0 (loss_f  
  ↳ **verifier:** Same finding; add that the unproved half is classically true (chord-min at x = y = 1/4 forces c <= 0 by strict concavity), so the correction is a scope statement, not a retraction. Surfaces the fix must touch: Papers/compression-intelligence/index.html:275, Pa
- **compression-intelligence-C-04** [major, conf 95, L2] `Papers/compression-intelligence/index.html:438 (§10 Conclusion)` · **confirmed** / novel / fix_ok  
  "on the differentiable class, a loss is minimized only at the truth iff it is an affine image of the logarithm"  
  ↳ evidence: This is the V2.0 wording that V2.1 note (iii) (line 479) says was corrected in §5 ("the proved biconditional requires c≤0 (+log x+d is chord-maximal)"). §5 (line 275) now says "with c ≤ 0"; §10 (line   
  ↳ fix: §10: "…iff it is an affine image of the logarithm with non-positive coefficient" (and see C-03 for what the kernel actually certifies).  
  ↳ **verifier:** Same finding. Fix must also touch dashboard/src/assets/compression-intelligence-paper.js (the served bundle carries the same SS10 sentence). Suggested wording: '...iff it is an affine image of the logarithm with non-positive coefficient' -- and, if C-03 is app
- **compression-intelligence-C-05** [major, conf 92, L3] `Papers/compression-intelligence/index.html:105 (abstract), Papers/compression-intelligence/inde` · **confirmed** / novel / fix_needs_change  
  Abstract: "The only non-tautological content remains three permanent sorrys". §7: "each literal Lean statement is a deliberately weak, non-vacuous shadow of the intended claim … Th  
  ↳ evidence: The Lean module says more than the paper: PhysProof/Foundations/Metatheory/CompressionIntelligence.lean:172-173 "their literal Props are provable with degenerate witnesses"; :189-191 "not open formal   
  ↳ fix: §7 caveat: add one sentence — "In fact each literal Prop is provable with a degenerate witness (named in the module docstrings: e.g. understands := (· = p)); the sorry is  
  ↳ **verifier:** Keep the SS7 caveat sentence as proposed. DROP the abstract rewrite 'only non-tautological content' -> 'only non-theorem content': the replacement is worse (they ARE theorems, with sorry bodies) and 'non-tautological' is defensible relative to the module's own

### compression-intelligence__literature — 14 findings (1 critical, 2 major, 5 minor, 6 enhancement)

- **compression-intelligence-L-002** [critical, conf 96, L2] `Papers/compression-intelligence/index.html:424 (§8 'Modern footing', BCL paragraph); same sente` · **confirmed** / novel / fix_needs_change  
  '... and supports authorship attribution, with "no pre-baked knowledge of linguistics" [Benedetto et al. 2002].' — a quoted phrase attributed to Benedetto, Caglioti & Loreto, PRL 8  
  ↳ evidence: pdftotext of arXiv:cond-mat/0108530 (the PRL paper) then `grep -i 'pre-baked' bcl.txt` → no match; the paper's own wording is 'It does not require any a priori knowledge' (bcl.txt line 402). The phras  
  ↳ fix: Re-attribute: 'with, as the video puts it, "no pre-baked knowledge of linguistics" [3Blue1Brown 2026b, 00:20]' — or quote BCL's own words: 'It does not require any a prio
- **compression-intelligence-L-001** [major, conf 97, L1] `Papers/compression-intelligence/refs.bib:151 (@article{faddeev1956} url field)` · **confirmed** / novel / fix_ok  
  url = {https://www.mathnet.ru/eng/rm7903} given as the locator for Faddeev, D. K. (1956), 'On the Concept of Entropy of a Finite Probabilistic Scheme', Uspekhi Mat. Nauk 11(1(67)),  
  ↳ evidence: WebFetch https://www.mathnet.ru/eng/rm7903 (2026-09-03) and its canonical form https://www.mathnet.ru/php/archive.phtml?wshow=paper&jrnid=rm&paperid=7903&option_lang=eng both return: M. I. Kadets, 'Un  
  ↳ fix: Replace the url with the correct Math-Net.Ru record, verified 2026-09-03: https://www.mathnet.ru/eng/rm7756 (canonical: https://www.mathnet.ru/php/archive.phtml?wshow=pap
- **compression-intelligence-L-005** [major, conf 90, L2] `Papers/compression-intelligence/index.html:271-275 (§5 'Only logarithms'), :438 (§10 'the piece` · **partially** / novel / fix_needs_change  
  'The sequel's mathematical centerpiece is an argument most treatments skip ... what makes logs special among all the functions with this shape? ... Session 735 turned that scene in  
  ↳ evidence: The characterization is a standard theorem of the proper-scoring-rule literature, not an argument treatments skip: pdftotext of Gneiting & Raftery, JASA 102(477) 359-378 (2007), gneiting.txt:813-817:   
  ↳ fix: In §5 replace 'an argument most treatments skip' with a sentence placing the result: 'This is the classical uniqueness of the logarithmic score as the only local strictly  
  ↳ **verifier:** severity: minor (was major). §5 fix: narrow the scope rather than concede novelty — 'an argument most machine-learning treatments skip' — and add one placing sentence: 'In the statistics literature this is the uniqueness of the logarithmic score among local st

### proof-indigestion__core — 17 findings (4 major, 10 minor, 3 enhancement)

- **proof-indigestion-C-001** [major, conf 92, L3] `Papers/proof-indigestion/index.html §11.1 (line ~497 'proves the 1961 lower bound χ(ℝ²) ≥ 4'); ` · **confirmed** / already_handled / fix_needs_change  
  "PhysProof/Combinatorics/MoserSpindle.lean proves the 1961 lower bound χ(ℝ²) ≥ 4 in two halves" and the theorem is named `chromatic_number_of_plane_ge_four`.  
  ↳ evidence: grep -n 'theorem chromatic_number_of_plane_ge_four' -A3 PhysProof/Combinatorics/MoserSpindle.lean → statement is `(∀ e ∈ moserEdges, sqDist (moserPoints e.1) (moserPoints e.2) = 1) ∧ (¬ ∃ c : Fin 7 →   
  ↳ fix: Add the ~10-line theorem that actually states the bound, e.g. `theorem no_3_colouring_of_plane : ∀ c : ℝ × ℝ → Fin 3, ∃ p q : ℝ × ℝ, sqDist p q = 1 ∧ c p = c q` proved by  
  ↳ **verifier:** Severity: the finder says major, the landed L-010 verdict says minor. I side with major and note the disagreement: this is the paper whose section 11.1 thesis is 'not that the number is right, but that WHICH PART OF IT HAS BEEN CHECKED is itself checkable', an
- **proof-indigestion-C-003** [major, conf 93, L2] `Papers/proof-indigestion/README.md ('The falsifier is stated: one external referee report refut` · **partially** / novel / fix_needs_change  
  "this project's rate of contributing definitive mathematics is exactly zero (`physproof_definitive_rate_eq_zero`). The falsifier is stated: one external referee report refutes it."  
  ↳ evidence: grep -n 'physproof_definitive_rate_eq_zero' -A2 PhysProof/Validation/ProofEconomyTest.lean → `(taoChain 682 682 682 13 0).capacity = 0`; the statement depends only on the last argument (canonicalizati  
  ↳ fix: In README.md, Papers/README.md and the papers-index entry replace 'The falsifier is stated: one external referee report refutes it' with 'The falsifier `physproof_indiges  
  ↳ **verifier:** Location corrected to PhysProof/Validation/ProofEconomyTest.lean:180 (PLAIN gloss); severity major -> minor (a Plain-Language Gloss governed by docs/PLAIN-LANGUAGE-PROTOCOL.md, not a kernel or paper claim). Fix: change the gloss's last sentence to '...The file
- **proof-indigestion-C-004** [major, conf 85, L3] `Papers/proof-indigestion/index.html §9 table row 'publication | 13 papers served publicly' and ` · **partially** / novel / fix_needs_change  
  "PhysProof's measured stage profile is 682 provenance-verified proofs, 13 published papers, 0 external referee reports".  
  ↳ evidence: git show 976d55d9e:dashboard/src/index.js | grep -c '_PAPER_HTML,' → 13 routed paper bundles (awareness, in-verse, aware-sun, chiang-reply, compression, proof-indigestion, yang-mills, bootstrap, gup,   
  ↳ fix: Pick one definition and use it everywhere: either relabel the Measurement/paper row 'papers served (13, incl. 3 predrafts)' or set the value to the ledger's published cou  
  ↳ **verifier:** Severity major -> minor (terminology, not arithmetic; the precise surfaces already say 'served'). Fix: change the bare 'published' to 'served' (or 'papers served publicly, three of them predrafts') at main.tex:60, index.html:108, index.html:483 alt text, Paper
- **proof-indigestion-C-012** [major, conf 88, L2] `Papers/proof-indigestion/index.html §11.1 second paragraph ('entries whose bounds have not been` · **confirmed** / already_handled / fix_needs_change  
  "That database is candid about its own weak point: entries whose bounds have not been independently checked carry an asterisk and 'require independent validation before research us  
  ↳ evidence: grep -rn -i 'independent validation\|research use' <optdb clone> (all files) → no hit; git log -S'independent validation' and -S'research use' over the clone's full history → no commit ever contained   
  ↳ fix: Replace the quotation with the README's actual words ('readers … should not blindly use the results on this site for any research-level publication, without first checkin  
  ↳ **verifier:** REFUTED sub-claim: 'the paper's motivating link between the asterisk and its chosen entry is weaker than stated'. The paper never claims C27a is asterisked - index.html:521 says the database is candid about weak verification generally, then 'we asked what an e

### proof-indigestion__literature — 17 findings (2 major, 9 minor, 6 enhancement)

- **proof-indigestion-L-001** [major, conf 95, L2] `Papers/proof-indigestion/index.html §11.1 (line ~213 of extracted text: 'That database is candi` · **confirmed** / novel / fix_ok  
  entries whose bounds have not been independently checked carry an asterisk and "require independent validation before research use." (presented as a verbatim quotation from the opt  
  ↳ evidence: Clone of https://github.com/teorth/optimizationproblems at scratchpad/agents/optdb: `git grep -n -i "independent validation" b114732f -- .` (the last commit on/before 2026-07-26, dated Sun Jul 26 12:3  
  ↳ fix: Replace the quotation with the README's actual wording, e.g.: the database marks bounds 'for which the level of available verification is currently at minimal levels' wit  
  ↳ **verifier:** Severity major stands. Autonomy: L2 for the paper body (non-gated paper) and L1 for the Lean NARRATIVE comment (comment, not statement). Surfaces the fix must touch: index.html:521, main.tex:492, MoserSpindle.lean:37-39, and rebuild dashboard/src/assets/proof-
- **proof-indigestion-L-009** [major, conf 95, L3] `Papers/proof-indigestion/index.html §11.1 line 525 ('recorded_bounds_are_not_tight states the g` · **confirmed** / novel / fix_ok  
  recorded_bounds_are_not_tight states the gap as a theorem … states in the kernel that this is NOT the record (5, de Grey 2018)  
  ↳ evidence: `sed -n 348,349p PhysProof/Combinatorics/MoserSpindle.lean` → `theorem recorded_bounds_are_not_tight : (4 : ℕ) < 5 ∧ (5 : ℕ) < 7 := by decide`. The statement is numeral arithmetic; it mentions neither  
  ↳ fix: Either (a) reword the paper/README to say the file RECORDS the gap in a docstring and a trivially-true arithmetic marker, or (b) give the theorem real content, e.g. defin  
  ↳ **verifier:** Major stands (a kernel claim described as carrying content it does not carry, in the honesty paper). Fix (a) — reword all five prose sites to 'a docstring-carried gap plus a trivially true arithmetic marker' — is L2 for paper/README and L1 for Lean comments; f

### language-of-thought__core — 13 findings (2 major, 9 minor, 2 enhancement)

- **language-of-thought-C-001** [major, conf 97, L2] `Papers/language-of-thought/index.html disclaimer block ('What this is'), ~line 101; bundle dash` · **confirmed** / novel / fix_ok  
  "This paper asks what that result does to a formal predicate defined three years earlier for an entirely different purpose."  
  ↳ evidence: The AWARENESS predicate was published April 2026 (index.html §1: 'published in April 2026 as The Participatory Proof'; CLAUDE.md: 'AWARENESS (session 257, paper published 2026-04)'). Kean et al. is da  
  ↳ fix: Replace 'three years earlier' with 'three months earlier' in index.html, then re-run scripts/bundle-language-of-thought-paper.js.  
  ↳ **verifier:** Fix as proposed ('three months earlier'; 'a few months earlier' or 'eleven weeks earlier' is exact). Surfaces: Papers/language-of-thought/index.html line 105, then rebundle via scripts/bundle-language-of-thought-paper.js (dashboard/src/assets/language-of-thoug
- **language-of-thought-C-002** [major, conf 95, L2] `Papers/language-of-thought/index.html §1, paragraph beginning 'Something specific. In June 2026` · **confirmed** / novel / fix_ok  
  "In June 2026 we published a companion module compiling an interpretability paper on global workspaces"  
  ↳ evidence: GlobalWorkspace.lean is the s713 module (its own docstrings: 'CANDOR (authoring audit, s713)'; README of this paper: 'Metatheory/GlobalWorkspace.lean (session 713)'). JOURNAL/session-713.md line 1: '#  
  ↳ fix: Change 'In June 2026' to 'In July 2026' (or 'A week after Kean et al. appeared, in session 713'). main.tex line 113 avoids the date and needs no change; rebundle.  
  ↳ **verifier:** Change line 146 to 'In July 2026' (or 'A week after Kean et al. appeared, in session 713'); rebundle. main.tex line 113 has no date. L2.

### language-of-thought__literature — 13 findings (9 minor, 4 enhancement)


### common-model__core — 22 findings (1 critical, 7 major, 11 minor, 3 enhancement)

- **common-model-C-001** [critical, conf 97, L3] `PhysProof/Validation/CognitiveArchitectureTest.lean:617-618 (brain_far_below_landauer_ceiling);` · **refuted** / novel / fix_wrong  
  HTML §9: 'The whole cortex — 86.1 billion neurons at ten spikes per second each — produces about 8.6×10^11 state changes per second. Nine to ten orders of magnitude of headroom (br  
  ↳ evidence: The kernel statement is `(861 : ℝ) / 10 * 10 ^ 9 * 10 * 10 ^ 9 < 67 / 10 * 10 ^ 21`. python3: 861/10*10**9*10*10**9 = 8.61e20 (an extra factor 10^9 versus the 8.61e11 the prose describes); 6.7e21/8.61  
  ↳ fix: Restate as `(10:ℝ)^9 * ((861:ℝ)/10 * 10^9 * 10) < 67/10 * 10^21` (or as an explicit ratio bound `67/10*10^21 / (861/10*10^9*10) > 10^9`), keep a docstring note of the s76  
  ↳ **verifier:** NO DEFECT. Withdraw. At most an optional L1 legibility edit: re-parenthesise the numerals so the 10^9 headroom factor is visually separated from the spike-rate product, with no claim of a prior error.
- **common-model-C-002** [major, conf 95, L3] `Papers/common-model/index.html abstract line 108 ('we state the four idealisations this rests o` · **confirmed** / novel / fix_needs_change  
  Abstract: 'retrieval time is F(f−1), linear in fan ... we state the four idealisations this rests on as hypotheses of the theorem.'  
  ↳ evidence: `theorem hdm_retrievalTime_linear_in_fan (F : ℝ) {f : ℕ} (hf : 1 < f) : retrievalTime F (activationOfCosine (1 / Real.sqrt f)) = F * (f - 1)` has exactly ONE hypothesis (1 < f). Orthonormality, equal   
  ↳ fix: Either (a) restate the theorem over the model: `(hq : Orthonormal ℝ q) (k : Fin f) (hf : 1 < f) : retrievalTime F (activationOfCosine (cueCosine (memoryVector (fun _ => 1  
  ↳ **verifier:** Same finding, severity minor-to-major (a claim about the FORM of a kernel statement, not about its truth -- the theorem is true and the three idealisations really are carried by the input). Surfaces the fix must touch, all printing the same claim: Papers/commo
- **common-model-C-003** [major, conf 90, L3] `Papers/common-model/index.html §5 lines 252-254 ('So a role-sensitive vector-symbolic encoding ` · **confirmed** / novel / fix_needs_change  
  'We prove Arora et al.'s parenthetical qualifier "(non-commutative circular convolution)" is necessary ... So a role-sensitive vector-symbolic encoding must break commutativity — b  
  ↳ evidence: What is kernel-checked is `(x ⊛ r) ⊛ y = (y ⊛ r) ⊛ x` and its contrapositive `¬∃ x r y, (x ⊛ r) ⊛ y ≠ (y ⊛ r) ⊛ x` — i.e. the TRIPLE-PRODUCT encoding conflates roles. The general conclusion is false:   
  ↳ fix: Qualify everywhere: 'necessary for the triple-product encoding x⊛r⊛y that Arora et al. use'; drop or rewrite 'a role-sensitive vector-symbolic encoding must break commuta  
  ↳ **verifier:** Same finding. Surfaces: Papers/common-model/index.html:255 (the finder's 252-254 is off by one to three); Papers/common-model/main.tex:533-534 (same sentence, NOT flagged by the finder); PhysProof/Foundations/Cognition/HolographicMemory.lean:286-292; PhysProof
- **common-model-C-004** [major, conf 92, L3] `PhysProof/Foundations/Cognition/AwarenessBridge.lean:452-466 (SemanticConvergence, ProofTheoret` · **confirmed** / novel / fix_needs_change  
  Lean docstrings: SemanticConvergence is 'Stated over a shared structure type'; ProofTheoreticConvergence is 'each formula entails the next'. Paper: the permanent sorry's shape 'ask  
  ↳ evidence: Definitions contradict their docstrings. `ProofTheoreticConvergence P := P.actr.Proves P.φA P.φA ∧ P.soar.Proves P.φSo P.φSo ∧ P.sigma.Proves P.φSi P.φSi` — each formula entails ITSELF (reflexivity),   
  ↳ fix: Fix the definitions to match the docstrings: ProofTheoretic — add a translation relation between languages (or state Proves across a shared Formula type) so φA ⊢ φSo ⊢ φS  
  ↳ **verifier:** Same finding, with the fix reordered. MINIMAL correct fix (L1/L2, no risk): correct the two docstrings -- ProofTheoreticConvergence is reflexivity, not cross-entailment; and disambiguate SemanticConvergence's 'Stated over a shared structure type, which is itse
- **common-model-C-005** [major, conf 90, L3] `Papers/common-model/index.html §9 theorem box line 363-364 ('its bit content is a real number r` · **confirmed** / novel / fix_ok  
  'A compact state space at any strictly positive precision ε admits a finite ε-net, so the number of ε-distinguishable states is finite and its bit content is a real number rather t  
  ↳ evidence: The 'bit content is a real number' step is `theorem precisionBits_finite (net : Finset X) : ∃ b : ℝ, precisionBits net = b := ⟨precisionBits net, rfl⟩` — vacuous (every term equals itself; `Real.logb   
  ↳ fix: Replace precisionBits_finite with a genuine statement, e.g. `∃ (net : Finset X), ↑net ⊆ S ∧ S ⊆ ⋃ x ∈ net, ball x ε ∧ precisionBits net = Real.logb 2 net.card` via Set.Fi  
  ↳ **verifier:** Same finding, scope narrowed: the vacuous `precisionBits_finite` is the defect (major, L3); the paper's citation list is clean and only the prose over-reaches (L2). The fix should PREFER pointing at the already-existing PhysProof/Foundations/Cognition/A2Constr
- **common-model-C-006** [major, conf 80, L2] `Papers/common-model/index.html abstract line 108 ('about 4.25 unassigned decades of 17.5') and ` · **confirmed** / novel / fix_needs_change  
  'as points the bands leave about 4.25 unassigned decades of 17.5'  
  ↳ evidence: Neither number is in the kernel: newell_verbalBands_not_contiguous proves only the three ratios 6, 24 and 1<r<13. Recomputing from the paper's own endpoints: gaps = log10(10)+log10(6)+log10(24)+log10(  
  ↳ fix: Correct to '~4.25 unassigned decades of the ~11.5-decade span from 100 µs to a year' (or state the endpoints that give 17.5), add the fourth exhibited ratio (100 ms / 10   
  ↳ **verifier:** Same finding, confidence raised to ~95 and severity raised to major (a wrong number in the abstract of a published paper). Corrected number: ~11.5 decades, 100 microseconds to a year. Surfaces: Papers/common-model/index.html:108 (abstract) and :263; Papers/com
- **common-model-C-013** [major, conf 65, L3] `Papers/common-model/index.html §9 line 354 ('Energy: nothing. A bound derived from physics: not` · **partially** / novel / fix_ok  
  'A2 — thermodynamic grounding arrives zero times. Not weakly, not in passing. Across eleven papers ... Energy: nothing. A bound derived from physics: nothing.'  
  ↳ evidence: The paper's own §6.3 and §8 rest on Redd & Younger pricing neural stochasticity by the THERMAL voltage kT/e — a thermodynamic energy scale (k_B T) invoked as a physical bound on realizable computation  
  ↳ fix: Replace the absolutes with the precise claim: 'no paper prices cognition against an energy/entropy budget (Landauer or Bekenstein); the one appearance of thermodynamics,   
  ↳ **verifier:** Severity DOWN from major to minor, confidence ~70. The defect is confined to one absolute clause -- 'A bound derived from physics: nothing' (index.html:354) -- which the paper's own section 6.3 contradicts. Keep the census numbers unchanged. Autonomy L2 is suf
- **common-model-C-021** [major, conf 85, L2] `Papers/common-model/index.html §3 'The 20 Hz ceiling' line 226 ('Three assumptions sit next to ` · **confirmed** / novel / fix_needs_change  
  'Three assumptions sit next to each other in Table 1 without being multiplied together.' / 'This is the consequence the 2017 consensus states the ingredients for and does not draw:  
  ↳ evidence: Laird, Lebiere & Rosenbloom (2017), body text (pdftotext of the AI Magazine PDF ojs.aaai.org/aimagazine/.../2744/2671, p. with Fig. discussion): 'The restriction to selecting a single deliberate act p  
  ↳ fix: Reword: 'The consensus statement notes the serial bottleneck in a sentence; it does not quantify it. The three theorems make the ceiling exact: 20 Hz, flat under module a  
  ↳ **verifier:** Same finding, but RELOCATED and with a corrected line number. The over-claim is in the LEAN, at PhysProof/Foundations/Cognition/CognitiveCycle.lean:58 and :460-462. The paper sentence the finder cites is at index.html:222 (not 226) and reads 'Three assumptions

### common-model__literature — 28 findings (7 major, 16 minor, 5 enhancement)

- **common-model-L-001** [major, conf 98, L1] `Papers/common-model/refs.bib @article{jackson2020} author field; Papers/common-model/main.tex \` · **confirmed** / novel / fix_needs_change  
  author = {Jackson, Charles L.} / 'C.~L.~Jackson, Thoughts on bands of action, CMCB 1(3) 710-716'  
  ↳ evidence: OJS metadata for https://ojs.library.carleton.ca/index.php/cmcb/article/view/2612: citation_author = 'Philip C. Jackson', citation_author_institution = 'TalaMind LLC' (curl + grep '<meta name="citatio  
  ↳ fix: refs.bib: author = {Jackson, Philip C.}; main.tex: P.~C.~Jackson. Note Jackson is also the 4th author of kralik2020, so the two entries should agree.  
  ↳ **verifier:** Papers/common-model/refs.bib:204 (author = {Jackson, Charles L.}), Papers/common-model/main.tex:1170 (\bibitem{jackson} C.~L.~Jackson) AND Papers/common-model/main.tex:584 ('Charles Jackson's complaint') name the author of 'Thoughts on bands of action' as Char
- **common-model-L-002** [major, conf 98, L1] `Papers/common-model/refs.bib @inproceedings{westyoung2017} author field; main.tex \bibitem{west` · **confirmed** / novel / fix_ok  
  author = {West, Robert L. and Young, Rebekah}  
  ↳ evidence: OJS metadata for article/view/2661: citation_author = 'Robert L. West', 'Jeremy T. Young' (both Institute of Cognitive Science, Carleton). index.html prints 'West, R. L., & Young, J. T. (2017)' (corre  
  ↳ fix: refs.bib: Young, Jeremy T.; main.tex: J.~T.~Young.  
  ↳ **verifier:** None
- **common-model-L-007** [major, conf 97, L2] `index.html abstract ('admit — citing two personal communications — that the test needs infinite` · **confirmed** / novel / fix_needs_change  
  Redd & Younger's two supporting citations (Kaplan 1995, Costa 2017) are both personal communications  
  ↳ evidence: Redd & Younger's own reference list (pdftotext of article/download/2649/2294) reads: 'Kaplan, D. and Glass, L. 1995. Understanding Nonlinear Dynamics. New York: Springer-Verlag.' — a published book —   
  ↳ fix: Abstract: 'citing a textbook caveat and one personal communication'. §8: 'One supporting citation is a textbook (Kaplan & Glass 1995); the other is a personal communicati  
  ↳ **verifier:** 'Both citations are personal communications' is false at SIX sites, not four: Papers/common-model/index.html:108 (abstract, 'admit -- citing two personal communications'), index.html:331, Papers/common-model/main.tex:758, Papers/common-model/refs.bib:163 (redd
- **common-model-L-012** [major, conf 90, L2] `index.html abstract ('as points the bands leave about 4.25 unassigned decades of 17.5') and §6.` · **partially** / novel / fix_wrong  
  Newell's verbal band table leaves about 4.25 unassigned decades of a ~17.5-decade span  
  ↳ evidence: Neither number is in the theorem: newell_verbalBands_not_contiguous proves only 60/10=6, 86400/3600=24 and 1 < 31556952/2592000 < 13. python3: log10(6)+log10(24)+log10(12.174) = 0.778+1.380+1.085 = 3.  
  ↳ fix: Either prove the decade count (state the four gaps and the span as a theorem over log10 bounds) and print the proved numbers, or delete the two unproved numerals. Correct  
  ↳ **verifier:** Papers/common-model/index.html:108 (abstract) and :263, Papers/common-model/main.tex:568, PhysProof/Foundations/Cognition/CognitiveCycle.lean:389-393, and dashboard/src/assets/common-model-paper.js print 'about 4.25 unassigned decades of ~17.5'. BOTH NUMBERS A
- **common-model-L-016** [major, conf 95, L2] `index.html §1 ('in Robert West's words in the Bulletin's introduction — it "led to the startlin` · **partially** / novel / fix_needs_change  
  The 'startling finding that the wide range of researchers in the room … agreed' passage is Robert West's own editorial prose  
  ↳ evidence: pdftotext of CMCB 'Introduction to Volume 1(2)' (article/download/2703/2345): the passage appears under the heading 'Symposium Description — John Laird (University of Michigan), Christian Lebiere (Car  
  ↳ fix: 'in the 2017 symposium description by Laird, Lebiere and Rosenbloom, reprinted in West's introduction to Volume 1(2)'. Same fix in main.tex, refs.bib note, README.  
  ↳ **verifier:** Only Papers/common-model/index.html:136 and dashboard/src/assets/common-model-paper.js attribute the 'startling finding' passage to Robert West. Fix there: 'in the 2017 symposium description by Laird, Lebiere and Rosenbloom, reprinted in West's introduction to
- **common-model-L-018** [major, conf 95, L2] `index.html §3 ('Steine-Hanson, Koh and Stocco tested the Common Model against two alternatives ` · **confirmed** / novel / fix_needs_change  
  The HCP test of the Common Model is the 2018 Procedia pilot (206 participants, two tasks, two alternatives)  
  ↳ evidence: Europe PMC record for DOI 10.1016/j.neuroimage.2021.118035: Stocco A, Sibert C, Steine-Hanson Z, Koh N, Laird JE, Lebiere CJ, Rosenbloom P, 'Analysis of the human connectome data supports the notion o  
  ↳ fix: Cite Stocco et al. 2021 in §3 and §11; add its seven-task result as Measurements in Validation/CognitiveArchitectureTest.lean (200 participants, seven tasks, six alternat  
  ↳ **verifier:** Same finding; two corrections to the fix. (1) AUTONOMY SPLIT: citing Stocco et al. 2021 in §3/§11, refs.bib and Appendix B is L2; the Lean half is L3 -- new Measurements in PhysProof/Validation/CognitiveArchitectureTest.lean and, critically, extending b2_parti
- **common-model-L-020** [major, conf 95, L2] `index.html abstract ('twenty-three numbered architectural assumptions') and §1 ('a table of twe` · **refuted** / novel / fix_wrong  
  Laird, Lebiere & Rosenbloom's Table 1 lists twenty-three numbered assumptions  
  ↳ evidence: pdftotext of the AI Magazine PDF (ojs.aaai.org/aimagazine/index.php/aimagazine/article/download/2744/2671), Table 1 'Standard Model Architectural Assumptions': A. Structure and Processing 1–5, B. Memo  
  ↳ fix: 'sixteen numbered assumptions in four groups (with lettered sub-points)' everywhere; or state the counting rule explicitly if a different one was intended. Lean prose onl  
  ↳ **verifier:** No defect. 'Twenty-three numbered architectural assumptions' is correct and is Laird et al.'s own count (Table 2's 23 assessment columns). Leave Papers/common-model/index.html:108, :138, :142, :177; main.tex:101, :173; refs.bib:47; PhysProof/Foundations/Cognit

### aware-sun__core — 26 findings (3 major, 20 minor, 3 enhancement)

- **aware-sun-C-001** [major, conf 92, L2] `Papers/aware-sun/index.html §8.1 line 352 ('The typed power-vs-energy budgets that make the cor` · **confirmed** / novel / fix_ok  
  typed PowerBudget/EnergyBudget in SolarComputeSubstrate.lean making the old bare comparison unstateable  
  ↳ evidence: The rate constants are bare ℚ (`def sunLandauerRate_coldSink_ops_per_s : ℚ`, `def sunLloydRestEnergyCeiling_ops_per_s : ℚ`); PowerBudget/EnergyBudget are used only by restEnergy_is_radiated_over_1e20_  
  ↳ fix: Reword both sentences: 'the typed budgets force the M☉c²/L☉ horizon into the open wherever a stock is compared to a flow; the bare ℚ rate comparison remains stateable (it  
  ↳ **verifier:** Unchanged in substance and severity (major -- a false claim inside a published ERRATUM, the one place the project's honesty discipline is most load-bearing). Four surfaces carry it and all four must move together: Papers/aware-sun/index.html:352 (§8.1) and :50
- **aware-sun-C-002** [major, conf 95, L2] `Papers/aware-sun/figures/fig9-atom-budget-ladder.svg ('Whole Earth (quantum) 1.3×10⁷² ops/s', '` · **confirmed** / novel / fix_needs_change  
  V4.1: 'nine "quantum" labels survived for the cost model V4.0 relabelled ab-initio DFT; all corrected.'  
  ↳ evidence: python3 extraction of <text> nodes from all 18 SVGs (this audit) still returns the word 'quantum' as the fidelity label in figs 9, 11, 12, 16 (five occurrences). `git log -1 -- fig9 fig11 fig12` = cc6  
  ↳ fix: Relabel the five strings to 'ab-initio' / 'ab-initio DFT 10⁷/atom·step' in figs 9, 11, 12, 16; rebundle (node scripts/bundle-aware-sun-paper.js); add a V4.2 changelog lin  
  ↳ **verifier:** Confirmed, severity major, with three corrections to the fix. (1) The count is 5 FIDELITY labels across 4 figures (fig9 x2, fig11 x1, fig12 x1, fig16 x1); fig12 also contains 'floor: quantum measurement (Heisenberg)', which is a CORRECT physics use and must NO
- **aware-sun-C-003** [major, conf 95, L1] `Papers/aware-sun/README.md (whole file; last commit 33270f785 2026-06-17)` · **confirmed** / novel / fix_needs_change  
  Status: V3.2 · 2026-06-17 · LIVE … Figures (17 hand-authored SVGs) … computronium (< asteroid belt) … N×10²² (quantum) … Publishing (deferred — local only) … make deploy + push hel  
  ↳ evidence: index.html is V4.1 · 2026-07-26 with 18 figures; Papers/README.md:23 and :56 say V4.1/LIVE; the paper withdrew 'below the asteroid belt' in V4.0 and relabelled 'quantum'→ab-initio, and retired reversi  
  ↳ fix: Rewrite README.md to V4.1: 18 figures, five permanent sorrys, V4.0 erratum summary (stock/flow × reversibility), belt claim withdrawn, ab-initio relabel, publishing statu  
  ↳ **verifier:** Confirmed, severity major, but AUTONOMY IS WRONG: this is not L1. Rewriting the README restates the permanent-sorry count, the withdrawn asteroid-belt claim and the retired 'quantum' fidelity -- content claims about a published paper, i.e. L2. Also the figure 

### aware-sun__literature — 14 findings (4 major, 5 minor, 5 enhancement)

- **aware-sun-L-001** [major, conf 97, L1] `Papers/aware-sun/index.html §7 'The hardware' paragraph (line 295, cite '[Bradbury 1997; Sandbe` · **confirmed** / novel / fix_ok  
  Inline citations still read 'Huston & Wright 2023' while the V4.1 changelog states: '"Huston & Wright 2023" credited a co-author who is not on the paper (arXiv:2309.06564 is Wright  
  ↳ evidence: grep -n 'Huston' Papers/aware-sun/index.html → 3 hits: line 343 (§7 hardware cite), line 487 (Literature section), line 546 (V4.1 changelog describing the correction). grep -n 'Huston' Papers/aware-su  
  ↳ fix: Replace 'Huston & Wright 2023' with 'Wright 2023' in both inline citations (§7 hardware, §Literature); update refs.bib huston2023 → author={Wright, Jason T.}, volume={956  
  ↳ **verifier:** Same defect; correct the evidence line numbers to index.html:295, :422 (inline cites), :526 (corrected entry), :506 (the changelog sentence asserting the fix), refs.bib:89, and note 3 occurrences in the single-line bundle. Fix as proposed (both inline strings 
- **aware-sun-L-002** [major, conf 92, L2] `Papers/aware-sun/index.html line 295 (§7 'The hardware') and line 422 (§Literature: 'Bradbury's` · **confirmed** / novel / fix_needs_change  
  'Phases 1–2 are the canonical megastructure: a Dyson swarm grown into a Matrioshka brain [Bradbury 1997; Sandberg 1999; Huston & Wright 2023] — nested computational shells, each ha  
  ↳ evidence: Wright 2023 (ApJ 956:34, arXiv:2309.06564), abstract, verbatim: 'I find that for computation and traditional work, there is little to no advantage to nesting shells (as in a "Matrioshka Brain"); that   
  ↳ fix: Rewrite the §7 sentence to state Wright's actual result: 'Wright [2023] shows that at the Landauer/Landsberg limit nesting adds no computational rate — a single outer she  
  ↳ **verifier:** Keep as major, narrowed to index.html:295 as the defect and :422 as an imprecision. Rewrite must not overstate in the other direction: Wright's result is 'little to no advantage', specifically for computation and traditional work at the Landsberg/Landauer limi
- **aware-sun-L-004** [major, conf 90, L2] `Papers/aware-sun/index.html §3 'Landauer compute ceiling' (line ~226), §8.1 (line ~372), Append` · **confirmed** / novel / fix_ok  
  'against a cold 2.725 K sink, ∼1.5×10⁴⁹' and §7: 'the outer cold shells approaching the cold-sink ceiling of §3'.  
  ↳ evidence: The paper's own Lean anchor carries a caveat the paper omits: PhysProof/Foundations/InformationThermodynamics/SolarComputeSubstrate.lean lines 248-253 and 336-342: 'Radiator-area caveat (V4): 2.7255 K  
  ↳ fix: Add one sentence to §3 (and a footnote to §7 'approaching the cold-sink ceiling'): 'The 2.7 K figure is an idealized upper bracket, not an operating point: dumping L☉ at   
  ↳ **verifier:** Confirmed at major, with the evidence corrected to 'one occurrence of "radiator" in the paper, at :507 in the V4.0 changelog, describing the Lean caveat rather than stating it'. Fix as proposed — the added sentence strengthens nothing and weakens nothing (Core
- **aware-sun-L-008** [major, conf 90, L3] `Papers/aware-sun/index.html §7 'The buildout' (extracted line 85: 'Phase 2 (Matrioshka brain, f` · **confirmed** / novel / fix_needs_change  
  Phase 2 — a full Dyson swarm/Matrioshka brain built from ~one Mercury mass (3.3×10²³ kg) — delivers ~10⁴⁹ ops/s, i.e. the cold-sink (2.7 K) Landauer ceiling.  
  ↳ evidence: The 10⁴⁹ figure is L☉/(k_B·2.7255 K·ln2), which requires the radiator to run at CMB temperature. A radiator dumping L☉ at temperature T needs area A = L☉/(σT⁴) (Stefan–Boltzmann; the paper's own sourc  
  ↳ fix: (1) Restate Phase 2 as '~10⁴⁷ ops/s at 1 AU (T≈390 K); ~3×10⁴⁷ if a Mercury mass of 0.01 kg/m² film is flown out to ~11 AU (T≈120 K); the 2.7 K ceiling of §3 would need ~  
  ↳ **verifier:** Confirmed at major, but NARROW it or it over-corrects. §7.1's 'buys the radiated-power budget of ~10^45-10^49 ops/s' (index.html:322) is a stated SINK-POLICY range (photosphere sink to CMB sink), and the 1 AU equilibrium value 1.0x10^47 sits inside it — that s

### objectivity-geometry__core — 11 findings (9 minor, 2 enhancement)


### objectivity-geometry__literature — 15 findings (2 major, 6 minor, 7 enhancement)

- **objectivity-geometry-L-001** [major, conf 97, L2] `Papers/objectivity-geometry/index.html §6 non-claim 5 ('Zwolak & Zurek\'s environment-structure` · **confirmed** / novel / fix_ok  
  NJP 14, 083010 (2012) 'The rise and fall of redundancy' is attributed to Zwolak & Zurek.  
  ↳ evidence: Crossref for doi 10.1088/1367-2630/14/8/083010 (fetched 2026-09-03): title 'The rise and fall of redundancy in decoherence and quantum Darwinism', authors C. Jess Riedel, Wojciech H. Zurek, Michael Zw  
  ↳ fix: HTML §6: 'Riedel, Zurek & Zwolak, "The rise and fall of redundancy in decoherence and quantum Darwinism," NJP 14, 083010 (2012) and Zwolak & Zurek, "Redundancy of einsele  
  ↳ **verifier:** Confirmed as filed; severity major and autonomy L2 both stand (C-004's verdict reconciles its own 'minor/L1' up to this grading). Two refinements to the fix. (1) The replacement must keep the sentence's grammar and its 'redundancy-internal' framing, e.g. '... 
- **objectivity-geometry-L-004** [major, conf 95, L2] `Papers/objectivity-geometry/index.html §8 ('superconducting circuits (Touil et al. 2025, below)` · **confirmed** / novel / fix_needs_change  
  Science Advances 11, eadx6857 (2025) is a paper by 'Touil et al.'  
  ↳ evidence: Crossref record for doi 10.1126/sciadv.adx6857 and Semantic Scholar (fetched 2026-09-03) both give: 'Observation of quantum Darwinism and the origin of classicality with superconducting circuits', aut  
  ↳ fix: Cite as 'Zhu et al. 2025' (Zhu, Salice, Touil, …, Mondaini), Science Advances 11, eadx6857, doi:10.1126/sciadv.adx6857, arXiv:2504.00781, with the full title; update refs  
  ↳ **verifier:** Fix text correct and non-weakening; four additions. (1) MISSING SURFACE: dashboard/src/html/darwinism.js:394 prints 'Touil et al. 2025 (superconducting)' with the same DOI in the live simulator's measurement table -- the finder listed the sibling paper and the

### einselection-coarse-grained__core — 17 findings (1 critical, 1 major, 13 minor, 2 enhancement)

- **einselection-coarse-grained-C-016** [critical, conf 90, L3] `Papers/einselection-coarse-grained/index.html §5.1 (lines ~404-412), §8 table row 3 (lines ~598` · **confirmed** / partially / fix_ok  
  "Daniels, Krakauer & Flack (2012) measured ... that sparse subsets of one to three individuals reconstruct the collective-conflict macro-variable: 72 ± 8% predictive accuracy again  
  ↳ evidence: Primary text (PMC3435159, fetched 2026-09-05), verbatim: 'The sparse groups found in our analyses indicate that predictable conflict participants in this system include co-occurring groups of related   
  ↳ fix: Paper: rewrite §5.1/§8/§9(4)/plain-terms box to state what was measured — 'the sparse conflict code's basis groups are 72 ± 8% socially meaningful (kin, policers, alpha f  
  ↳ **verifier:** Confirmed in full, at higher confidence than filed (95, primary source re-quoted twice). The fix is correct as written and, importantly, honest in the right direction: it preserves the numeric fields and the interval theorem 0.64 > 0.43, relabelling rather tha
- **einselection-coarse-grained-C-017** [major, conf 90, L3] `Papers/einselection-coarse-grained/index.html §5.1 (lines ~408-411: 'model KL divergences of 0.` · **confirmed** / partially / fix_ok  
  KL 0.04 (sparse) vs 0.21 bits ('dense shuffled null') — presented alongside the 72/30 figures as the same sparse-vs-null comparison  
  ↳ evidence: Primary text verbatim: 'Sparse coding fits the fight size distribution better than the spin-glass model, with a Kullback-Leibler divergence from the empirical distribution of 0.04 bits compared to the  
  ↳ fix: §5.1: 'the sparse model fits the fight-size distribution at 0.04 bits KL against 0.21 bits for the pairwise maximum-entropy (spin-glass) model'; same in CollectiveComputa  
  ↳ **verifier:** Confirmed as stated; severity major is right. The fix is correct and preserves the theorem. Three additions. (1) The rename `dkfDenseKL` -> `dkfSpinGlassKL` also requires updating `dkf_sparse_kl_ratio`'s docstring at CollectiveComputationTest.lean:203-204, whi

### einselection-coarse-grained__literature — 11 findings (3 major, 4 minor, 4 enhancement)

- **einselection-coarse-grained-L-001** [major, conf 97, L2] `Papers/einselection-coarse-grained/refs.bib @article{Touil2025}; index.html §8 table row 'Touil` · **confirmed** / partially / fix_needs_change  
  refs.bib: author = {Touil, Akram and others}, title = {Observation of quantum Darwinism with superconducting circuits}, journal = Science Advances, year 2025 (no volume/issue/artic  
  ↳ evidence: Crossref record for 10.1126/sciadv.adx6857 (fetched 2026-09-05): title 'Observation of quantum Darwinism and the origin of classicality with superconducting circuits'; authors Zitian Zhu, Kiera Salice  
  ↳ fix: refs.bib: author = {Zhu, Zitian and Salice, Kiera and Touil, Akram and Bao, Zehang and Song, Zixuan and Zhang, Pengfei and Li, Hekang and Wang, Zhen and Song, Chao and Gu  
  ↳ **verifier:** Papers/einselection-coarse-grained/refs.bib @article{Touil2025} and index.html:596 (SS8 table) + :665 (SS10 ref 12) attribute doi:10.1126/sciadv.adx6857 to 'Touil, Akram and others' / 'A. Touil et al.' and give the title as 'Observation of quantum Darwinism wi
- **einselection-coarse-grained-L-004** [major, conf 88, L3] `Papers/einselection-coarse-grained/index.html §5.1 ('72 ± 8% predictive accuracy against 30 ± 1` · **confirmed** / partially / fix_needs_change  
  Paper: Daniels, Krakauer & Flack (2012) measured 'that sparse subsets of one to three individuals reconstruct the collective-conflict macro-variable: 72 ± 8% predictive accuracy ag  
  ↳ evidence: Source full text (PMC3435159, fetched 2026-09-05), verbatim: 'In our monkey society, the sparse code of conflict is composed of related individuals, the policers, and the alpha female' (abstract) and   
  ↳ fix: Relabel, do not renumber: the ℚ values 72/100 ± 8/100 and 30/100 ± 13/100 are correct as numbers, and the interval-separation falsifier 0.64 > 0.43 stays valid — but what  
  ↳ **verifier:** CRITICAL (raised from major). Papers/einselection-coarse-grained/index.html:405-410 (SS5.1), :598-602 (SS8 table 'sparse-code vs null accuracy'), SS9 item 4, the plain-terms box after SS5.2; README.md thesis bullet; papers-index SKILL.md; PhysProof/Validation/
- **einselection-coarse-grained-L-005** [major, conf 95, L2] `Papers/einselection-coarse-grained/index.html §1 bullets 'einselection' ('Zurek 2003, Eqs. 3.3–` · **confirmed** / partially / fix_ok  
  'Decoherence kills superpositions of pointer states and preserves the pointer states themselves (Zurek 2003, Eqs. 3.3–3.5)' and 'the predictability sieve ... the operational criter  
  ↳ evidence: Zurek RMP 75, 715 (2003), text extracted from arXiv quant-ph/0105127 PDF (pdftotext; scratch file zurek2003.txt): Eqs. (3.3)–(3.5) sit in §III 'CHAOS AND LOSS OF CORRESPONDENCE' and read χ ≃ ∂_x V/∂_x  
  ↳ fix: Paper §1: 'Zurek 2003, §IV.A, Eqs. 4.2–4.5' for the einselection model and 'Zurek 2003, §IV.D (and §V.C in phase space)' for the predictability sieve. Einselection.lean:   
  ↳ **verifier:** Papers/einselection-coarse-grained/index.html SS1 attributes 'decoherence kills superpositions of pointer states and preserves the pointer states themselves' to 'Zurek 2003, Eqs. 3.3-3.5' and the predictability sieve to 'Zurek 2003, SSII.C'. In RMP 75, 715 (ar

### quantum-cyclic-universe__core — 15 findings (3 major, 9 minor, 3 enhancement)

- **quantum-cyclic-universe-C-02** [major, conf 92, L3] `Papers/quantum-cyclic-universe/index.html line 195 (Capstone theorem box) + PhysProof/Physics/C` · **confirmed** / novel / fix_needs_change  
  Paper: 'from the single premise of a commensurable spectrum, the model is (i) exactly periodic, (ii) ..., (iii) with a positive finite period, and (iv) a Boltzmann-Brain-safe perio  
  ↳ evidence: Lean statement (BoltzmannBrainBound.lean:126-129): conjunct (iv) is `((10 : ℝ) ^ 10 < Real.exp ((10 : ℝ) ^ 66))` — a closed numeric constant with no occurrence of E, ω, `period ω`, or hcomm; proof ter  
  ↳ fix: Paper: reword (iv) as 'the admissible window [10^10, e^{10^66}] is non-empty — a fact about constants, independent of the spectrum'; drop 'Every conjunct is derived ... t  
  ↳ **verifier:** Locations corrected: Papers/quantum-cyclic-universe/index.html:203-204 (Capstone box); PhysProof/Physics/Cosmology/CyclicUniverse/BoltzmannBrainBound.lean:69-71 (module docstring, the 'lying in' phrasing), :112-133 (decl docstring, the 'Every conjunct is deriv
- **quantum-cyclic-universe-C-03** [major, conf 90, L2] `Papers/quantum-cyclic-universe/index.html line 240 (§4 theorem box 'The cosmological constant f` · **confirmed** / partially / fix_ok  
  'the Hilbert dimension D = e^{3π/(GΛ)} is a determined function of (G, Λ), not a free parameter.' cited to `dimension_determined_by_Lambda` inside a green Theorem box; the §4 lead   
  ↳ evidence: DeSitterConstraints.lean:195-196: `theorem dimension_determined_by_Lambda (G Λ : ℝ) : dS_dimension G Λ = Real.exp (3 * Real.pi / (G * Λ)) := rfl` — reads back `def dS_dimension G Λ := Real.exp (dS_ent  
  ↳ fix: In the §4 box, state that `dimension_determined_by_Lambda` is a definitional restatement (rfl) and that the kernel content of the de Sitter module is the monotonicity pai  
  ↳ **verifier:** As filed, with severity minor (not major) and paper location index.html:252 / lead :250. Fix is correct and does not weaken anything. Add to the fix: rebundle dashboard/src/assets/cyclic-universe-paper.js. Guard against over-correction -- do NOT let the reword
- **quantum-cyclic-universe-C-01** [major, conf 95, L3] `Papers/quantum-cyclic-universe/index.html line 249 (§4 theorem box 'The Past Hypothesis is the ` · **confirmed** / partially / fix_needs_change  
  'S_QB ≥ 0 for every admissible state, with equality for a state concentrated in a one-dimensional macrostate.' and §2: 'Coarse-graining partitions Hilbert space into macrostate sub  
  ↳ evidence: `structure Coarsegraining` has only `herm` (Hermitian entries) and `complete` (Σ_a M a = 1); the docstring itself says 'idempotency is not encoded as a field; nonnegativity of p_a is carried as an exp  
  ↳ fix: Paper (L2): in the §4 box write 'S_QB ≥ 0 whenever every Born weight p_a is nonnegative (which holds for genuine orthogonal projectors; the Lean structure records Hermiti  
  ↳ **verifier:** Same defect, corrected locations and a changed Lean remedy. LOCATIONS: Papers/quantum-cyclic-universe/index.html:259 (Sec.4 box 'The Past Hypothesis is the entropy minimum') and :178 ('orthogonal projectors Pi_a'); PhysProof/Physics/Cosmology/CyclicUniverse/Bo

### quantum-cyclic-universe__literature — 9 findings (2 major, 6 minor, 1 enhancement)

- **quantum-cyclic-universe-L-01** [major, conf 90, L2 ] `Papers/quantum-cyclic-universe/index.html line 162 (§2 'The fundamental period is $T_* = 2\pi/\` · **confirmed** / novel / fix_needs_change  
  "the spectrum is commensurable when there is a scale ω>0 with every E_k an integer multiple of ω. The fundamental period is T_* = 2π/ω."  
  ↳ evidence: CDD v1 (pdftotext of arXiv:2605.30405v1, lines 236-244) define commensurability as Ẽ_k = p_k ω_* 'where ω∗ is some fiducial energy scale and {pk} is a set of coprime integers', and only then call T_*   
  ↳ fix: Paper §2: 'T_* = 2π/ω is a period of the evolution (the fundamental period when the integers p_k over populated modes are coprime, as CDD assume in eq. 6); we prove perio  
  ↳ **verifier:** Same defect, but the fix is incomplete on three axes. (a) SITE LIST: repo-wide `grep -rn 'fundamental period' --include='*.lean' --include='*.html' --include='*.js'` (excluding .lake and META/audit) returns NINE live sites; the finding lists four. Missing: Spe
- **quantum-cyclic-universe-L-02** [major, conf 80, L2] `Papers/quantum-cyclic-universe/index.html Abstract ('Their central observation: if the energy-e` · **confirmed** / novel / fix_needs_change  
  "Their central observation: if the energy-eigenvalue differences are commensurable ... the evolution becomes exactly periodic with period T_* = 2π/ω"  
  ↳ evidence: CDD v1 lines 127-129: 'In an earlier paper [79] it was noted that if the energy differences Ei − Ej are all commensurable ... then the evolution is not merely recurrent, but exactly periodic with a fi  
  ↳ fix: Add reference: S. M. Carroll, Completely Discretized, Finite Quantum Mechanics, Found. Phys. 53, 90 (2023), doi:10.1007/s10701-023-00726-6, arXiv:2307.11927. Rephrase abs  
  ↳ **verifier:** Confirmed, but SEVERITY SHOULD DROP major → minor, and the fix needs one more surface. On severity: the uncredited 'earlier paper' is by Sean M. Carroll, the C of CDD, so 'Their central observation' attributes the fact to a set that contains its originator — t

### validation-as-proof__core — 23 findings (6 major, 14 minor, 3 enhancement)

- **validation-as-proof-C-001** [major, conf 95, L2] `Papers/validation-as-proof/index.html (served; footer says 'rendered from validation-as-proof.m` · **confirmed** / novel / fix_needs_change  
  Served HTML is the render of the md. The s738 audit report (META/papers-accuracy-audit-2026-07-26.md §3/§7) records that corrections were published via a 'Corrections section' and   
  ↳ evidence: grep -c 'conflation of two sources' md=1 html=0; md has heading '## Corrections (2026-07-26)' (grep -nE '^## ' md line 594) — html has no such <h2> (grep of <h2>/<h3> list ends at 'References'). Sente  
  ↳ fix: Re-render index.html from the md (the Corrections section and the 224->227 fix), then re-run node scripts/bundle-validation-as-proof-paper.js; add the corrections date to  
  ↳ **verifier:** FIX MUST CHANGE: 'Re-render index.html from the md' would REGRESS the page. My scratch re-render drops four hand edits present only in index.html: (1) <meta property=og:url>, <meta property=og:site_name> and <link rel=canonical> (render-paper.py emits none); (
- **validation-as-proof-C-002** [major, conf 98, L2] `Papers/validation-as-proof/index.html Conclusion, paragraph beginning 'Running alongside the th` · **confirmed** / partially / fix_needs_change  
  'Eight node-bounds have been converted so far — the BCS gap ratio, the Josephson flux quantum, the three quantum-speed-limit coefficients, the de Sitter entropy, the electroweak Hi  
  ↳ evidence: grep -c 'Eight node-bounds' -> 1 in md, html and js; grep -c 'sixty node-bounds' -> 5 in md and html. The s738 refresh (audit §'validation-as-proof internals': 'eight'->60) updated five sites and miss  
  ↳ fix: Change the Conclusion sentence to 'Sixty node-bounds (68 at the September 2026 recount) ... the first eight being the BCS gap ratio, ...' so the enumerated list is explic  
  ↳ **verifier:** Same fix, with 68 -> 66: 'Sixty node-bounds (66 at the September 2026 recount) ... the first eight being the BCS gap ratio, ...'. Surfaces the fix must also touch: Papers/validation-as-proof/index.html:348 and dashboard/src/assets/validation-as-proof-paper.js 
- **validation-as-proof-C-003** [major, conf 90, L2] `Papers/validation-as-proof/index.html §2.B final paragraph ('A reasonable estimate is that ~15–` · **confirmed** / partially / fix_needs_change  
  '~15–20% of PhysProof's TestablePrediction content is genuine AIAA-validation ... Compounded with the 42.9% coverage figure ... roughly 6–8%'  
  ↳ evidence: The paper's own §2.E says the sixty derived bounds 'are, by construction, the theory-derived-bound category §2.B already identified as the genuine AIAA-validation subset'. 60/227 = 26.4% from derived   
  ↳ fix: Recompute the validation-subset fraction from the live chip count plus the named non-derived validation theorems (e.g., derived 68 + shift-detection + hierarchy + Landaue  
  ↳ **verifier:** Same finding, corrected inputs and level. Recompute uses 66 derived (chip regex, verified) over 282 experiments (README AUTO-STATE) times coverage_pct 40.0 -> the derived-only floor is ~9.4%; adding the CODATA shift-detection, mass-hierarchy and Landauer/Tsire
- **validation-as-proof-C-006** [major, conf 92, L2] `Papers/validation-as-proof/index.html §3.B 'Three structural defenses exist for this surface. F` · **confirmed** / novel / fix_ok  
  'Four mutation classes (value shift on Z mass; digit-transposition on α^{-1}; unit-confusion on proton mass ...; sign-flip on electron mass) each generate a named ¬(mutant.consiste  
  ↳ evidence: PhysProof/Validation/MutationTest.lean:198 `alpha_mutant_rejected` rejects the transposed α^{-1} only against the tight CODATA 1σ band [137.035999156, 137.035999198]; MutationTest.lean:223 `alpha_tran  
  ↳ fix: Amend §3.B: 'the α^{-1} digit-transposition mutant is rejected only against the CODATA 1σ band and PASSES the canonical [137.03, 137.04] bound (alpha_transposed_passes_ca  
  ↳ **verifier:** Fix is correct. One category correction: the SS3.B sentence is LITERALLY TRUE as written (each of the four classes does generate a named neg-consistentWith theorem), so the category is 'under-disclosure', not 'statement-drift' -- state the amendment as adding 
- **validation-as-proof-C-007** [major, conf 93, L2] `Papers/validation-as-proof/index.html §2.C last paragraph ('the consistency proof against [0, 2` · **confirmed** / novel / fix_needs_change  
  Consistency proofs check central-value containment; measurement uncertainty is not propagated.  
  ↳ evidence: PhysProof/Validation/Consistency.lean:113 `Measurement.consistentWith (m) (bound : Set ℝ) : Prop := m.interval ⊆ bound` with docstring 'consistent with T iff [v-u, v+u] ⊆ B'; TestablePrediction.lean:2  
  ↳ fix: Rewrite: 'the consistency proof checks that the whole 1σ interval [0.95, 1.03] lies inside the generous bound [0, 2]; what is not propagated is uncertainty ON THE BOUND,   
  ↳ **verifier:** Fix must also correct the BOUND, not just the semantics. Rewrite SS2.C as: 'the consistency proof checks that the whole 1sigma interval [0.95, 1.03] lies inside the bound [0.93, 2] (LandauerTest.lean:287, tightened from [0, 2] at pass 21) -- the half-width IS 
- **validation-as-proof-C-008** [major, conf 88, L2] `Papers/validation-as-proof/index.html §5.D ('The literature is decisive. Bell's theorem ... rul` · **confirmed** / novel / fix_ok  
  Bell's theorem rules out literal digital physics; the Wikipedia article (retrieved May 17, 2026) says digital-physics models 'have so far been disqualified experimentally ... using  
  ↳ evidence: WebFetch of https://en.wikipedia.org/wiki/Digital_physics (2026-09-05): the article now says 'Deterministic classical cellular-automaton models are local hidden-variable theories, and as such are cons  
  ↳ fix: Narrow to 'Bell's theorem plus the loophole-free experiments rule out local-hidden-variable digital physics (classical deterministic cellular automata); quantum-cellular-  
  ↳ **verifier:** Fix is correct. It must ALSO touch Tension 7's Resolution (md:404), which repeats the same overclaim verbatim ('Bell's theorem and Lorentz/symmetry considerations rule out literal digital physics'), plus index.html and dashboard/src/assets/validation-as-proof-

### validation-as-proof__literature — 32 findings (13 major, 16 minor, 3 enhancement)

- **validation-as-proof-L-001** [major, conf 98, L2] `Papers/validation-as-proof/validation-as-proof.md:422 (Conclusion); index.html line ~360 ('Eigh` · **confirmed** / partially / fix_needs_change  
  "Eight node-bounds have been converted so far — the BCS gap ratio, the Josephson flux quantum, the three quantum-speed-limit coefficients, the de Sitter entropy, the electroweak Hi  
  ↳ evidence: The same document says "sixty node-bounds" 8 times (intro line 17, §2.E line 120, §6.A line 271, §6.E, §6.F, Tension 3, Conclusion bullet line 416). `grep -c 'Eight node-bounds' Papers/validation-as-p  
  ↳ fix: Replace 'Eight node-bounds have been converted so far — <seven names>' with 'Sixty-six node-bounds (as of 2026-09) have been converted so far, including <seven names>' on  
  ↳ **verifier:** Papers/validation-as-proof/validation-as-proof.md:422 (+ index.html:~360 and dashboard/src/assets/validation-as-proof-paper.js, 1 hit each) still reads 'Eight node-bounds have been converted so far', contradicting 'sixty node-bounds' at md:17/:120/:271/:314/:4
- **validation-as-proof-L-002** [major, conf 95, L2] `Papers/validation-as-proof/validation-as-proof.md:131 (§2.E recon paragraph); index.html:207; b` · **confirmed** / partially / fix_ok  
  "the optimal-cloning `5/6` ceiling (still an asserted literal — only the structural `no_cloning` falsifier ruling out `F = 1` is derived); and the Holevo … and Tsirelson `‖C‖ ≤ 2√2  
  ↳ evidence: Tree today carries `theorem universal_cloning_matches_derived`, `theorem chsh_tsirelson_matches_derived`, `theorem rydbergEnergy_eV_matches_derived`, `theorem rydbergFrequency_matches_derived` (grep o  
  ↳ fix: Rewrite the recon paragraph in past tense ('At the June 2026 snapshot the recon excluded …; three of those — Rydberg, optimal cloning 5/6, Tsirelson — have since gained `  
  ↳ **verifier:** unchanged from the finding, with one addition: the Myrheim-Meyer, su(3) dim = 8 and Holevo exclusions named in the same sentence are still accurate (no *_matches_derived theorem carries those names), so only the Rydberg / optimal-cloning / Tsirelson clauses ne
- **validation-as-proof-L-004** [major, conf 96, L2] `Papers/validation-as-proof/index.html (served) and dashboard/src/assets/validation-as-proof-pap` · **confirmed** / novel / fix_ok  
  md §'Corrections (2026-07-26)' lists ten s738 corrections (Singh conflation, MMLU, Phi-4, Schaeffer satire, NSF FMitF, ARIA, NUREG, Sandia, Mathlib date, Wheeler stats).  
  ↳ evidence: `grep -c 'Corrections (2026-07-26)\|conflation of two sources' Papers/validation-as-proof/index.html` -> 0 and the same grep over the bundle -> 0, while the md has the section. The corrected body text  
  ↳ fix: Append the Corrections section to index.html (and rebuild the bundle) so the erratum is served, matching the practice in the other amended papers.  
  ↳ **verifier:** Papers/validation-as-proof/validation-as-proof.md:594-609 carries a ten-item 'Corrections (2026-07-26)' erratum that appears on NEITHER served surface (0 hits in index.html and in dashboard/src/assets/validation-as-proof-paper.js), although s738 edited index.h
- **validation-as-proof-L-005** [major, conf 97, L2] `validation-as-proof.md:338 (§8): "verifying all of Mathlib at 20–50% the speed of the C++ refer` · **confirmed** / novel / fix_ok  
  Lean4Lean verifies Mathlib "at 20–50% the speed of the C++ reference"  
  ↳ evidence: arXiv:2403.14064 abstract (fetched 2026-09-05): "our new checker is competitive with the original, running between 20% and 50% slower and usable to verify all of Lean's mathlib library." 20–50% slower  
  ↳ fix: "verifying all of Mathlib while running 20–50% slower than the C++ reference".  
  ↳ **verifier:** unchanged; add that the error runs against the cited work (it understates Lean4Lean's performance) and that all three surfaces carry exactly one occurrence.
- **validation-as-proof-L-012** [major, conf 90, L3] `validation-as-proof.md:57 (§1.E churn cost), :153 (§3.B), :239 (§5.C component (b)), :420 (Conc` · **refuted** / novel / fix_wrong  
  "pre-registered evaluation gates against named future-PDG releases … remain unimplemented"; "measurements are external now"; all Measurements cite PDG 2024 / CODATA 2022  
  ↳ evidence: pdg.lbl.gov/2026/ (fetched 2026-09-05) serves 'The Review of Particle Physics (2026)', Int. J. Mod. Phys. A 41, 2630011 (2026). The 'named future PDG release' the paper's third architectural enhanceme  
  ↳ fix: Cite PDG 2026 (IJMPA 41, 2630011) in §1.E/§3.B/Conclusion; state that the third enhancement's first target has arrived; land the first gate: `PhysProof/Validation/PreRegi  
  ↳ **verifier:** Downgrade to an ENHANCEMENT with no paper defect: the Review of Particle Physics (2026) (IJMPA 41, 2630011) has now been published, so the third architectural enhancement's forward-gate target has arrived. The paper's own statements about it (md:153, md:239, m
- **validation-as-proof-L-014** [major, conf 75, L2] `validation-as-proof.md:159 (§3.C Digital twins)` · **confirmed** / novel / fix_ok  
  Kemkar et al. (2024) is "the closest cross-domain analog where 'verifiable' is taken seriously as methodology"; "their multi-scale validation protocol (tissue-level, cell-level, mo  
  ↳ evidence: Frontiers in Physiology 15:1473125 (fetched full text 2026-09-05): the article proposes a tissue-level agent-based modeling protocol into which cellular ODE/Boolean models are embedded; its validation  
  ↳ fix: "their tissue-level modeling protocol, which embeds cellular models and proposes validation against tumour imaging, is a cross-domain analog of validation-as-methodology   
  ↳ **verifier:** md:159 attributes to Kemkar et al. (2024) a 'multi-scale validation protocol (tissue-level, cell-level, molecular-level cross-checking)'. The article proposes two validation comparisons - tissue-level ABM output against tumour imaging (spheroid diameters, aspe
- **validation-as-proof-L-016** [major, conf 85, L2] `validation-as-proof.md:478 (References, 'Douglas, F. (n.d.)') and :41 (§1.C)` · **confirmed** / novel / fix_ok  
  "Douglas, F. (n.d.). Formalization of free quantum field theory. Harvard Mathematics / Lean community in-progress tracking. https://leanprover-community.github.io/" — "the public a  
  ↳ evidence: WebFetch of the cited URL (leanprover-community.github.io, 2026-09-05) lists no physics project and nothing about free QFT or Douglas. No such 'tracking page' is identifiable from the citation; the in  
  ↳ fix: Either locate the real artifact (a Michael R. Douglas CMSA talk/preprint on formalizing QFT in Lean, with URL and date) and cite it with the correct name, or delete the r  
  ↳ **verifier:** unchanged, with the resolution supplied: the real artifact is Michael R. Douglas, 'Axioms for physical reasoning: codifying the Seiberg-Witten solution in Lean', arXiv:2607.06379 (7 July 2026) - see L-026. Replace 'Douglas, F. (n.d.)' with it and rewrite md:41
- **validation-as-proof-L-020** [major, conf 85, L2] `validation-as-proof.md:31 (§1.A seL4 paragraph)` · **confirmed** / novel / fix_ok  
  "~340 lines of ARM assembly, ~1,200 lines of boot code, and hardware behavior are all assumptions, with \"small defects… detected in every class of unverified code in the kernel\"   
  ↳ evidence: Full text of Klein et al. SOSP 2009 (sigops.org PDF, pdftotext) contains '8,700 lines of C code and 600 lines of assembler' and '200,000 lines of Isabelle script' (verified) but NO '340', '1,200'/'120  
  ↳ fix: Either locate the real source of the 340/1,200-line figures and the 'every class of unverified code' sentence (candidates: seL4 FAQ 'proof' page, Heiser's seL4 whitepaper  
  ↳ **verifier:** unchanged; add that the SOSP 2009 text does support the paper's substantive point in its own words ('We assume correctness of compiler, assembly code, and hardware'), so the sentence can be repaired without losing anything, and that I additionally checked the 
- **validation-as-proof-L-021** [major, conf 85, L2] `validation-as-proof.md:75 (§2.B, AIAA definitions in quotation marks) and :94 ("the AIAA distin` · **confirmed** / novel / fix_ok  
  Verification = "determining if a computational simulation accurately represents the conceptual model"; validation = "determining if a computational simulation represents the real w  
  ↳ evidence: AIAA G-077-1998 definitions as reproduced by NASA GRC's NPARC V&V glossary (grc.nasa.gov/www/wind/valid/tutorial/glossary.html, fetched 2026-09-05): Verification — 'The process of determining that a m  
  ↳ fix: Quote the three AIAA definitions verbatim (with the glossary URL) and rewrite line 94 as: 'AIAA's calibration is defined by parameter adjustment; we adopt the stricter op  
  ↳ **verifier:** unchanged, with two additions: (a) the AIAA Sec. 4.2 claim at md:75 could not be verified (G-077-1998 is paywalled) - only the three definitions are settled, via the NASA GRC NPARC glossary, which attributes them to AIAA G-077-1998; so cite that glossary with 
- **validation-as-proof-L-022** [major, conf 88, L1] `validation-as-proof.md:528 (References, Miranda et al.) and :291 (§6.C table 'compilation 12.5–` · **partially** / novel / fix_needs_change  
  "VeriBench: A benchmark for evaluating language-model capabilities in end-to-end code verification. Proceedings of ICML 2025 AI4Math Workshop"; "compilation rates 12.5–60%"  
  ↳ evidence: icml.cc/virtual/2025/52376 (fetched): exact title 'VeriBench: End-to-End Formal Verification Benchmark for AI Code Generation in Lean 4', authors Miranda, Zhou, Nie, Obbad, Aniva, Fronsdal, Kirk, Soyl  
  ↳ fix: Correct the title and author list; replace '12.5–60%' with 'Claude 3.7 Sonnet 12.5%, LLaMA-70B 0%, self-optimizing agent ≈90%' (113 tasks).  
  ↳ **verifier:** md:528 prints 'VeriBench: A benchmark for evaluating language-model capabilities in end-to-end code verification' as the title; that string is a phrase from the abstract, and the real title is 'VeriBench: End-to-End Formal Verification Benchmark for AI Code Ge
- **validation-as-proof-L-026** [major, conf 92, L2] `validation-as-proof.md:41 (§1.C 'Douglas et al. effort … no published peer-reviewed paper … as ` · **confirmed** / novel / fix_ok  
  "The Douglas et al. effort to formalize free quantum field theory at Harvard remains, at time of writing, an in-progress program … no published … paper by that name has appeared"  
  ↳ evidence: arXiv:2607.06379 (2026-07-07, fetched): Michael R. Douglas, 'Axioms for physical reasoning: codifying the Seiberg–Witten solution in Lean' — proposes 'a short list of explicit, named physical postulat  
  ↳ fix: Replace the Douglas (n.d.) entry with arXiv:2607.06379; rewrite §1.C; add a §6.F sibling paragraph: 'Douglas (2026) — explicit named physical postulates, validated by a n  
  ↳ **verifier:** unchanged; add that md:41's claim is date-stamped 'as of the May 2026 cutoff' and so was accurate when written - the edit is a live-page refresh, not a correction - and that the Douglas abstract's Clay-problem framing makes it relevant to docs/YANG-MILLS-CONST
- **validation-as-proof-L-030** [major, conf 85, L1] `validation-as-proof.md:576 (References, Wheeler 1990)` · **confirmed** / novel / fix_needs_change  
  "Wheeler, J. A. (1990). Information, physics, quantum: The search for links. In W. H. Zurek (Ed.), Complexity, entropy, and the physics of information (pp. 309–336). Addison-Wesley  
  ↳ evidence: Crossref and OpenAlex for DOI 10.1201/9780429500459-19 (fetched 2026-09-05): 'Information, Physics, Quantum: The Search for Links', container 'Feynman and Computation' (CRC Press; the Hey-edited volum  
  ↳ fix: Either cite the Feynman and Computation reprint (Hey, A. J. G. (Ed.), Feynman and Computation, Perseus 1999 / CRC 2018, ch. 19, pp. 309–336, DOI 10.1201/9780429500459-19)  
  ↳ **verifier:** md:576 (+ index.html:425 + bundle) grafts the Feynman and Computation reprint's pagination (pp. 309-336, per Crossref 10.1201/9780429500459-19) onto the Zurek 1990 Addison-Wesley volume. Papers/awareness/refs.bib:472, Papers/in-verse-elephant/index.html:404 an
- **validation-as-proof-L-031** [major, conf 88, L2] `validation-as-proof.md:45 (§1.C), :269-273 (§6.A 'Bobbin's named gap'), :316 (§6.F 'no empirica` · **confirmed** / novel / fix_ok  
  "Bobbin et al. (2024) explicitly named the empirical-anchoring gap and did not fill it"; "Bobbin et al. — closest analog by language and intent; explicit gap-namer; no empirical la  
  ↳ evidence: arXiv:2605.16169 (2026-05-15, Ugwuanyi, Jones, Velkey & Josephson — the Bobbin et al. group), 'LeanBET: Formally-verified surface area calculations in Lean' (abstract + HTML fetched 2026-09-05): 'a fu  
  ↳ fix: Add LeanBET to §1.C/§6.A/§6.F: 'Josephson's group has since (LeanBET, May 2026) built an executable, verified BET pipeline over experimental isotherms; its empirical chec  
  ↳ **verifier:** unchanged, with two precisions for the wording: the single non-machine-precision case is a 0.03% deviation on the UiO-66 dataset (not a failure), and LeanBET's external check is against a Python reference IMPLEMENTATION (BETSI), not against a measurement - so 

### yang-mills__core — 49 findings (1 critical, 25 major, 21 minor, 2 enhancement)

- **yang-mills-C-001** [critical, conf 97, L2] `Papers/yang-mills/index.html:514 (§3 Step 2 Lean anchor); drafts/03-dag.tex; dashboard/src/asse` · **confirmed** / novel / fix_needs_change  
  "the well-definedness of the Wilson partition function is captured by wilsonAction_continuous composed with Haar-measure integrability inherited from Mathlib"  
  ↳ evidence: grep -rn wilsonAction_continuous PhysProof scripts docs .sorry-db -> no hits at HEAD; git grep wilsonAction_continuous 9a75b26f6 -- PhysProof -> no hits at the paper's own pin. The only declarations w  
  ↳ fix: Replace with a declaration that exists (e.g. wilsonAction_continuum_limit, or the actual partition-function definition in MassGapFromLattice.lean if one exists) after ope  
  ↳ **verifier:** Same defect; sharpen the fix. `wilsonAction_continuum_limit` is NOT a substitute -- it is a continuum-limit statement, not a well-definedness-of-Z statement, and swapping one name for a differently-shaped one repeats the error. Nothing in LatticeGaugeTheory.le
- **yang-mills-C-002** [major, conf 95, L2] `Papers/yang-mills/index.html:426, 415, 418 (§1 'The lone orange is informative', Fig. 1 caption` · **confirmed** / novel / fix_ok  
  "The single orange node in Figure 1 is mass_gap_lattice, declared in PhysProof/Targets/MassGapFromLattice.lean. Its status is ready ... mass_gap_lattice states the lattice version   
  ↳ evidence: grep -rnw mass_gap_lattice PhysProof -> only `id: mass_gap_lattice` in the YAML header of MassGapFromLattice.lean:2 and blockedBy lists; no theorem/def/axiom of that name at HEAD or pin. It is a .sorr  
  ↳ fix: Say 'the .sorry-db target node mass_gap_lattice (tracking PhysProof/Targets/MassGapFromLattice.lean)' and name the actual Lean statement it tracks (lattice_massGap_unifor  
  ↳ **verifier:** Confirmed as stated. Two extra surfaces the fix must touch: index.html:179 ('Orange nodes (1, the lone mass_gap_lattice) are ready') and :418 ('The lone orange node, mass_gap_lattice, is a lattice-strand final-assembly target'), plus drafts/01-introduction.tex
- **yang-mills-C-003** [major, conf 92, L2] `Papers/yang-mills/index.html:458 (C1), 432, 179; Fig. 1 source caption at :413; :1601 (Conclusi` · **confirmed** / novel / fix_ok  
  "The graph is a directed acyclic structure whose vertices are Lean 4 modules, whose edges are kernel-checked import statements" / "the kernel-checkable directed acyclic structure l  
  ↳ evidence: scripts/render-figure1-yang-mills.py reads .sorry-db['nodes'] and follows n['blockedBy'] (hand-declared YAML tags), then adds the Clay axiom as a discrete node. Replicating its logic on the pin's .sor  
  ↳ fix: Rewrite C1/§1 to say vertices are .sorry-db tracking targets and edges are declared blockedBy dependencies; drop 'kernel-checked import statements' and 'kernel-checkable'  
  ↳ **verifier:** Confirmed. One correction to the evidence: the project memory `phantom_blockers` is about the SORRY-level `blocked_by` field, not the NODE-level `blockedBy` the generator walks; I verified the node-level field directly instead (hand-declared YAML ids, no build
- **yang-mills-C-004** [major, conf 96, L2] `Papers/yang-mills/index.html:179, 418, 428, 430, 436 vs :415 and :490` · **partially** / partially / fix_ok  
  §1: "Yellow nodes (10) are named-open: each carries a tracked sorry with a retirement plan"; "The retirement plans are the yellow ones"; "Where it says 'yellow' a reader can read a  
  ↳ evidence: The V0.2 correction note claims §1 was fixed, but the §1 paragraphs at :179, :418, :428, :430, :436 still carry the old gloss (grep -n 'named-open' index.html). Replicating the generator: all 10 yello  
  ↳ fix: Apply the V0.2 yellow correction to the five §1 paragraphs (and the matching drafts/01-introduction.tex), or remove the false 'corrected §1' claim at :490.  
  ↳ **verifier:** Same defect, corrected locations: the false gloss survives at index.html:179, :418 and :436 (three paragraphs, not five); :428/:430 need a lighter touch. Mirror in drafts/01-introduction.tex and dashboard/src/assets/yang-mills-paper.js. Autonomy L2 is right.
- **yang-mills-C-005** [major, conf 93, L2] `Papers/yang-mills/index.html:428 (§1), :415 (caption), :536 (Step 4)` · **confirmed** / novel / fix_ok  
  "The ten yellow nodes in Figure 1 cluster in the Pregeometry sub-tree ... The quantum-field-theoretic spine of the pillar (§§3, 6) is uniformly green"; Step 4: "the only step in {1  
  ↳ evidence: Generator logic on pin .sorry-db: yellow = {causal_embedding, cdt, classical_sequential_growth, dimensional_emergence, spin_network, spinfoam_model, sprinkling, tensor_network} (8 Pregeometry) + margo  
  ↳ fix: State '8 of the 10 yellow nodes are Pregeometry; the other two are margolus_levitin_foundations (info-thermo) and symmetry_recovery (Constructive QFT)' and drop 'uniforml  
  ↳ **verifier:** Confirmed as stated. The fix should also reconcile :415's caption ('concentrated in the Pregeometry cluster (structural adjacency, not YM-core)') which carries the same 10-vs-8 slip, and note that SymmetryRecovery.lean is the file whose three L4 placeholders (
- **yang-mills-C-006** [major, conf 95, L2] `Papers/yang-mills/index.html:128, 415, 420, 474 (C7)` · **confirmed** / novel / fix_ok  
  "the command python3 scripts/release-audit.py --pillar yang-mills returns the verdict map underlying Figure 1 in under 50 ms" / "Every claim in this paper is reproducible at HEAD v  
  ↳ evidence: Ran it (48 ms wall, rc 1): output is 'Verdict: BLOCKED (4 blocker(s))' plus four blocker lines (fermionDualMapExt, fermionDualMapExt_ιMulti, weighted_stepFun_L2_convergence, spectral_theorem_bounded_s  
  ↳ fix: Attribute Figure 1 to scripts/render-figure1-yang-mills.py (or a documented .sorry-db query) and restrict the release-audit.py claim to what it prints (pillar exit-criter  
  ↳ **verifier:** Confirmed. One refinement to the finder's input-file point: C7 (:474) lists four JSON files while the script opens five (docs/pillar-criteria.json is the fifth and is the one that actually drives the verdict) -- but §10 at :1407 does disclose the fifth explici
- **yang-mills-C-007** [major, conf 95, L2] `Papers/yang-mills/index.html:548 (Step 5), :746 (§6.1 'status=open'), :1018 (§6 closing), :1282` · **confirmed** / partially / fix_ok  
  Five places say lattice_to_wightman_unconditional_strong 'remains open' / 'is open' / 'status=open'; §12 :1536 (V0.2 correction) says it closed in session 450.  
  ↳ evidence: At pin 9a75b26f6 the body was `sorry` (git show 9a75b26f6:PhysProof/Targets/MassGapFromLattice.lean | sed -n 1542,1560p). At HEAD (MassGapFromLattice.lean:1564-1640) it is fully proved via os_reconstr  
  ↳ fix: Propagate the :1536 correction to :548, :746, :1018, :1282 and the §12 heading (rename to 'The strong form closed at the declared witness level; the intended witness is o  
  ↳ **verifier:** Confirmed, with six locations not five (:548, :746, :1018, :1282, the §12 heading at :1532, and :1534). The fix is right and should add the axiom disclosure: the closure runs through os_reconstruction_with_mass_gap_and_nontriviality_axiom, so 'closed' means cl
- **yang-mills-C-010** [major, conf 85, L2] `Papers/yang-mills/index.html:175; drafts/01-introduction.tex:22-23` · **confirmed** / novel / fix_needs_change  
  "Glimm and Jaffe's program [Glimm & Jaffe 1987] closed the 2- and 3-dimensional cases under stringent assumptions; the 4-dimensional case sits beyond their reach"  
  ↳ evidence: In context the 'cases' are the Yang-Mills mass-gap problem. Glimm–Jaffe's constructive programme established scalar φ⁴₂/φ⁴₃ (and P(φ)₂, Yukawa₂) — not Yang–Mills in 2 or 3 dimensions. 2-D YM is exactl  
  ↳ fix: 'Glimm and Jaffe's programme constructed scalar φ⁴ theories in 2 and 3 dimensions; for gauge theories only the 2-D case is under rigorous control (Driver 1989, Sengupta 1  
  ↳ **verifier:** Confirmed defect; the fix needs one change. The finder's replacement adds three citations (Driver 1989, Sengupta 1997, Levy 2003) that are NOT in Papers/yang-mills/refs.bib -- I checked, and the file has no driver/sengupta/levy entry -- and this session's web-
- **yang-mills-C-012** [major, conf 95, L2] `Papers/yang-mills/index.html:126, 179, 415, 418, 458 ('at HEAD', 'at the present commit', 'repr` · **confirmed** / partially / fix_ok  
  "The Yang-Mills pillar subgraph at HEAD: 109 nodes ... 97 green, 10 yellow, 1 orange, 1 red"; "Every claim in this paper is reproducible at HEAD"  
  ↳ evidence: Replicating the generator on the current .sorry-db: 73 seed targets, 128-node closure, 113 green / 10 yellow / 5 orange (connection, lattice_limit, lcqft, os_recon, renormalization_group); mass_gap_la  
  ↳ fix: Replace every 'at HEAD' / 'present commit' with 'at pin 9a75b26f6 (session 447)' and add one sentence giving the HEAD-of-revision recount.  
  ↳ **verifier:** Confirmed. Add a defect the finder missed inside the same V0.2 note: index.html:684 says re-running the generator today prints '109 nodes' against 'a graph that now has 113'. 113 is the HEAD GREEN count, not the HEAD total -- the total is 129 (113 green + 10 y
- **yang-mills-C-013** [major, conf 93, L2] `Papers/yang-mills/index.html:464 (C3), :1040 (§7 Spotlight preamble), :436, :1524 (§12 'The fif` · **confirmed** / partially / fix_ok  
  "Fifty axioms declared in files under yang-mills.scope_paths carry retirement plans naming a target PhysProof file and a rough LOC estimate ... Every retirement plan names a PhysPr  
  ↳ evidence: python over the pin's .axiom-stratification.json (git show 9a75b26f6:.axiom-stratification.json): the 50 in-scope axioms split 11 L2 / 3 L3 / 36 L4; all 36 L4 are `*Holds.placeholder` / `*P.placeholde  
  ↳ fix: State the split honestly: '11 L2 axioms carry charter retirement plans (file + LOC); 3 L3 are physics-standard references; 36 L4 are frontier-research placeholders with n  
  ↳ **verifier:** Confirmed, with the exact split 11 L2 / 3 L3 / 36 L4 (the finder's 'at most 11-14' is right but the number is exactly 11). The L3 three are mathlib_debt_limit_cluster_decomposition, mathlib_debt_limit_temperedness and order_plus_number_eq_geometry -- physics-s
- **yang-mills-C-014** [major, conf 92, L2] `Papers/yang-mills/index.html:680 (§5 Rendering)` · **confirmed** / novel / fix_ok  
  "Each commit to the main branch triggers a CI step that regenerates .sorry-db, the four detector reports, .proof-kind-summary.json, .axiom-stratification.json, .module-import-graph  
  ↳ evidence: No CI configuration exists (ls .github/workflows .build.yml .builds -> none; no gitlab/travis/drone files). .git/hooks/post-commit only syncs Claude.Nature.md and heartbeats.md. Regeneration and deplo  
  ↳ fix: Replace with: 'The data files are regenerated by the session close-out (`make end`) and the bundle is deployed by `make deploy`; the live dashboard reflects the last depl  
  ↳ **verifier:** Confirmed as stated; the proposed replacement text is accurate. One addition: the same paragraph's downstream claims at :1411 ('The dashboard tracks HEAD continuously') and :700 ('the dashboard reflects HEAD continuously') inherit the same falsehood and must b
- **yang-mills-C-015** [major, conf 94, L2] `Papers/yang-mills/index.html:598 (Step 10 'Classifier verdict: axiom-discharged') vs :718, :102` · **confirmed** / novel / fix_ok  
  Step 10: yang_mills_existence_and_mass_gap_unconditional "Classifier verdict: axiom-discharged (the unconditional companion is honestly named-axiom-discharged, not vacuous)"; §6: e  
  ↳ evidence: Pin .sorry-db: `theorem yang_mills_existence_and_mass_gap_unconditional` status=done proof_kind=genuine (python over git show 9a75b26f6:.sorry-db). The classifier never recorded axiom-discharged for i  
  ↳ fix: Step 10: 'classifier verdict: genuine (a known detector limit — the body destructures constructive_yang_mills_existence_axiom, so substantively it is axiom-discharged)'.   
  ↳ **verifier:** Confirmed, with one scoping correction: yang_mills_existence_and_mass_gap_unconditional is NOT one of the nine §6 companions (§6.1-§6.9 are lattice_to_wightman, ym_reflection_positive, yang_mills_continuum_limit, os_reconstruction_with_mass_gap, wightman_to_ha
- **yang-mills-C-016** [major, conf 92, L2] `Papers/yang-mills/index.html:134 (abstract), :449 (C2), :460, :1024` · **partially** / novel / fix_needs_change  
  "proved nine of its supporting capstones sorry-free" / "≥ 9 sorry-free unconditional companion theorems ... lake build" / "no theorem's body is naked axiom dispatch"  
  ↳ evidence: .axiom-closure-census.json (2026-09-01) puts 7 of the 9 §6 entries in `impure`: lattice_to_wightman_unconditional and os_reconstruction_with_mass_gap_unconditional close through os_reconstruction_with  
  ↳ fix: Abstract/C2: 'nine sorry-free unconditional companions, seven of which close through named project axioms (the axiom carries the content); two are axiom-free'. Add a per-  
  ↳ **verifier:** Same defect, corrected numbers: index.html:134 ('proved nine of its supporting capstones sorry-free'), :449 (C2), :460 and :1024 should read 'nine sorry-free unconditional companions, SIX of which close through named project axioms that carry the content; THRE
- **yang-mills-C-017** [major, conf 93, L3] `Papers/yang-mills/index.html:893, :899, :903 (§6.6); :1127 (§7 #8 mathlib_debt_limit_kernel_wea` · **confirmed** / novel / fix_ok  
  "The latter verification is where weighted_stepFun_L2_convergence becomes the named-referent blocker (Layer 1)" ... "The named *_continuous-form variant weighted_stepFun_L2_converg  
  ↳ evidence: .refuted-axioms.json lists weighted_stepFun_L2_convergence (refuted s800/s801/s902) and integralBounded_indicatorBdd_tendsto_axiom as KERNEL-REFUTED and still declared (PVMIntegration.lean:2001; asser  
  ↳ fix: Add a V0.3 note: 'weighted_stepFun_L2_convergence was kernel-refuted in s800 (weighted_stepFun_L2_convergence_refuted); stones_theorem_forward's closure carries it and is  
  ↳ **verifier:** Confirmed as stated. Two refinements. (a) The paper is a July-2026 document and the s800/s803 refutations predate it, so this is a publication-time defect, not drift. (b) The pillar-criteria.json half of the fix is the sharper one and should be filed separatel
- **yang-mills-C-018** [major, conf 90, L2] `Papers/yang-mills/index.html:783-807 (§6.3), :718, :1024` · **confirmed** / novel / fix_ok  
  yang_mills_continuum_limit_unconditional: "status=done, proof_kind=genuine"; counted among the nine genuine companions  
  ↳ evidence: .inhabitation-only.json (s888 registry) entry: {name: yang_mills_continuum_limit_unconditional, reason: 'own s248 docstring: the existential-inhabitation form ... inhabitation reduces to exists-positi  
  ↳ fix: Re-label §6.3 as inhabitation-only (six-bucket classifier, s888) and reduce the 'nine genuine' to eight, or state the count under the five-bucket classifier of the pin ex  
  ↳ **verifier:** Confirmed. The fix is right and should take the second branch it offers, not the first: do NOT silently reduce 'nine genuine' to eight -- state both classifiers ('genuine under the five-bucket classifier of the pin; reclassified inhabitation-only under the six
- **yang-mills-C-019** [major, conf 90, L2] `Papers/yang-mills/index.html:1000, :1006, :1008 (§6.9)` · **confirmed** / novel / fix_needs_change  
  "(2) the mass gap implies colour confinement [Glimm & Jaffe 1987, Ch. 18]"; "The SSH model is a real condensed-matter Hamiltonian [Glimm & Jaffe 1987, Ch. 10] for the polyacetylene  
  ↳ evidence: Glimm & Jaffe's *Quantum Physics* contains neither the Su–Schrieffer–Heeger polyacetylene model (Su, Schrieffer, Heeger, PRL 42 (1979) 1698) nor a theorem that a mass gap implies colour confinement (t  
  ↳ fix: Cite SSH 1979 for the model; drop the GJ Ch. 18 confinement claim or rephrase as 'is expected to accompany' with a lattice-gauge reference (e.g. Wilson 1974 / Seiler 1982  
  ↳ **verifier:** Confirmed on all three, with one change to the fix. The proposed replacement for (b) -- 'is expected to accompany' with Wilson 1974 / Seiler 1982 -- still asserts a physical linkage the Lean chain does not use; the eight-step chain at :1000 is explicitly narra
- **yang-mills-C-027** [major, conf 96, L2] `Papers/yang-mills/index.html:1274 (§8 'Relationship to §3 step 10') vs :418 (§1 V0.2 correction` · **confirmed** / novel / fix_ok  
  §8: "Steps 1 through 9 are green or yellow ... a ready node awaiting final-assembly proof (step 2 via mass_gap_lattice, the lone orange)". §1 :418 claims: "V0.2 correction: §8 prev  
  ↳ evidence: grep -n 'step 2 via mass_gap_lattice' index.html -> line 1274 still carries the sentence the V0.2 note says was corrected; §3 Step 2 (:514) gives 'Classifier verdict: genuine'. The correction was appl  
  ↳ fix: Rewrite :1274 to match :418 ('mass_gap_lattice is a lattice-strand target inside §6.1, not a DAG step; steps 1-3 and 5-9 are green, step 4 yellow') and mirror in drafts/0  
  ↳ **verifier:** Confirmed as stated. The proposed replacement is right; add that step 2's own §3 entry (:514) is where the green verdict lives, so §8 should simply point there rather than re-narrating the colour. Mirror in drafts/08-clay.tex and dashboard/src/assets/yang-mill
- **yang-mills-C-028** [major, conf 93, L2] `Papers/yang-mills/index.html:1036, :1103-1112 (§7 #6), :1187 (table row stones_theorem_bijectio` · **confirmed** / novel / fix_ok  
  "The Yang-Mills pillar declared fifty named-open axioms in its scope_paths at the pin commit ..., ten of which are spotlighted below" — spotlight #6 is margolus_levitin_action_lowe  
  ↳ evidence: docs/pillar-criteria.json scope_paths does not include PhysProof/Axioms/; the pin stratification's 50 in-scope names (python filter) do not contain margolus_levitin_action_lower_bound_axiom (git grep   
  ↳ fix: Either replace #6 with an in-scope axiom (e.g. mathlib_debt_limit_temperedness or cubitt_perez_wolf_encoding_computable, both in the fifty) or say 'ten high-use axioms in  
  ↳ **verifier:** Confirmed. The finder's replacement candidates check out: mathlib_debt_limit_temperedness (L3, ThermodynamicLimit.lean) and cubitt_perez_wolf_encoding_computable (L2, Targets/SpectralGapUndecidability.lean) are both inside the pin's 50. Prefer the SECOND branc
- **yang-mills-C-030** [major, conf 90, L2] `Papers/yang-mills/index.html:1127-1140 (§7 #8), :1191-1192 and :1198 (table rows)` · **confirmed** / partially / fix_ok  
  "#8 mathlib_debt_limit_kernel_weak_star — 7 YM-uses ... Retirement plan. New PhysProof/Analysis/Measure/WeightedBanachAlaoglu.lean, ~250 LOC"; table rows horizontalLift_ode_existen  
  ↳ evidence: grep -rnE '^(axiom|theorem|def) (mathlib_debt_limit_kernel_weak_star|horizontalLift_ode_existence|horizontalLift_ode_uniqueness|courant_fischer_intermediate_k_axiom)' PhysProof -> no declarations at H  
  ↳ fix: Add per-row status notes in a V0.3 pass: '#8 retired <session>'; 'horizontalLift_ode_* withdrawn s840 — the pair was jointly inconsistent'; 'courant_fischer_intermediate_  
  ↳ **verifier:** Confirmed, with the allowlist correction: the courant_fischer hold is recorded in .modesty-allowlist.json, not in META/audit-2026-09-03/raw/mechanical-baseline.txt (that file only reports the hit). The finding's sharp end is the part NOT covered by any allowli
- **yang-mills-C-031** [major, conf 95, L1] `Papers/yang-mills/index.html:1282 (§8 forward pointer), :1534-1538 (§12), :1587 (Future work)` · **confirmed** / novel / fix_needs_change  
  "lattice_to_wightman_unconditional_strong (a stricter variant requiring stronger continuity and convergence assumptions)"; §12: "requires stronger continuity and convergence hypoth  
  ↳ evidence: MassGapFromLattice.lean:1564-1580: the strong form has exactly the hypotheses of lattice_to_wightman_unconditional ([TopologicalSpace G] [Group G] [CompactSimpleLieGroup G]) and adds one *conclusion*   
  ↳ fix: '(a stricter variant whose conclusion additionally asserts a non-zero two-point function, ruling out the trivial-vacuum witness)'.  
  ↳ **verifier:** Confirmed; the replacement wording is right. Two changes. (a) Autonomy is L2, not L1: this rewrites three paragraphs of §12 plus a Future-work item and a §8 forward pointer -- it is a content change, not a mechanical one. (b) It must be landed together with C-
- **yang-mills-C-033** [major, conf 92, L1] `Papers/yang-mills/index.html:1340 (§9 'Anchoring as constraint'); revision history :1626` · **confirmed** / novel / fix_ok  
  "The 33% axiom-experiment coverage figure — roughly 41 of the 123 project axioms at the pin commit have at least one tightly-coupled experimental benchmark (33 % of 123, not 33 of   
  ↳ evidence: git show 9a75b26f6:.axiom-dependency-matrix.json -> stats: total_axioms 123, axioms_with_experiment_coverage 35, coverage_pct 28.5 (reachable_coverage_pct 50.4 over the 62 axioms with any usage). 41/1  
  ↳ fix: '35 of the 123 project axioms at the pin (28.5 %; 50.4 % of the 62 axioms with any downstream use)'. Also the pin README's '~33%' should be reconciled.  
  ↳ **verifier:** Confirmed; use the proposed replacement verbatim -- '35 of the 123 project axioms at the pin (28.5 %; 50.4 % of the 62 axioms with any downstream use)'. Note the 33 % figure ALSO appears twice more in the same sentence ('The 33% axiom-experiment coverage figur
- **yang-mills-C-034** [major, conf 90, L2] `Papers/yang-mills/index.html:1330 (§9 'The falsifier coupling')` · **confirmed** / novel / fix_ok  
  "The session-273-onwards convention is that any theorem at the physics-extended (L4) level of axiom-stratification.py must name at least one Popper falsifier in Validation/*Test.le  
  ↳ evidence: grep -n -i falsif scripts/axiom-stratification.py -> no hits; L4 is assigned by membership in frontierResearchItems (script lines 142-145, 290-291). At pin all 36 in-scope L4 axioms have reason 'Liste  
  ↳ fix: Delete the sentence or restate the actual rule (L4 = frontier-research registry membership; experiment coverage is measured separately by axiom-dependency-matrix.py and i  
  ↳ **verifier:** Confirmed as stated. Take the second branch of the fix (restate the actual rule) rather than deleting: the paragraph's surrounding point -- that the physics-extended layer is where empirical coupling belongs -- is worth keeping, and the honest version is 'L4 m
- **yang-mills-C-035** [major, conf 92, L2] `Papers/yang-mills/index.html:1332 (§9 falsifier coupling, 'Outward') vs :1316` · **confirmed** / novel / fix_ok  
  "The glueball benchmark constrains M to within roughly ±50 MeV of the lattice estimate; an analytical proof yielding a continuum M outside this range would fail the benchmark."  
  ↳ evidence: Same section (:1316) and GlueballTest.lean:277 at pin: `theoreticalBound := Set.Ioi 0` — the only bound the Lean instance checks is positivity; the two mutation falsifiers use Icc 0 (1/2) and Icc 3 5.  
  ↳ fix: Replace with: 'The benchmark's Lean bound is (0, ∞); it falsifies only a non-positive gap. The 1.71 GeV value is context, not a constraint on the Clay statement, which fi  
  ↳ **verifier:** Confirmed; one evidence correction. The instance is at GlueballTest.lean:361, not :277 (:277 is pion_mass_pdg), and the finder's 'two mutation falsifiers use Icc 0 (1/2) and Icc 3 5' did NOT reproduce -- the other TestablePrediction bounds in the file are Set.
- **yang-mills-C-040** [major, conf 92, L2] `Papers/yang-mills/index.html:1448, :1459 (row 6), :1476 (row 21)` · **confirmed** / novel / fix_ok  
  "Ten rows are 'addressed' (sorry-free, classifier-genuine Lean theorems matching the Eriksson intent)" — including row 6 "Bakry–Émery curvature Ric(SU(N)) = N/4 — addressed" and ro  
  ↳ evidence: At pin: SpecialOrthogonalGroup.lean:2175 `def bakryEmeryCurvature_SUN (N : ℕ) : ℝ := N / 4` with only `bakryEmeryCurvature_SUN_pos : 0 < N/4`; SymmetryRecovery.lean:317 `def hypercubicGroupOrder : ℕ :  
  ↳ fix: Demote rows 6 and 21 to 'stub (value asserted by definition)' and recount (8/21/8/2), or prove them: card of the hyperoctahedral group as Fintype.card (Equiv.Perm (Fin 4)  
  ↳ **verifier:** Confirmed, with corrected line numbers (SpecialOrthogonalGroup.lean:2203, not :2175; SymmetryRecovery.lean:340, not :317) and one strengthening: the Lean source ALREADY says row 6 is not addressed, in an in-file honesty note from session 647 that predates the 
- **yang-mills-C-041** [major, conf 93, L2] `Papers/yang-mills/index.html:1544, :1548, :1554, :1560 (§12 'Witness depth (declared vs intende` · **confirmed** / novel / fix_ok  
  §6.1: "The declared witness is the lattice measure on a finite-volume lattice with a compact gauge group, parameterised over a Haar measure ... The gap is small." §6.3: "The declar  
  ↳ evidence: Each contradicts the paper's own §6: §6.1 (:742) says the declared witness is the trivial-vacuum ymOSTheory with Schwinger functions identically zero, routed through an axiom — no lattice measure appe  
  ↳ fix: Rewrite the four paragraphs from the Lean statements: declared witnesses are (6.1) zero Schwinger functions + OS axiom, (6.3) constant gap 1, (6.6) subsingleton branch +   
  ↳ **verifier:** Confirmed on all four, and this is the most consequential finding in the unit after C-003: §12's witness-depth audit is the paper's own honesty instrument, and it is describing theorems the paper does not contain. The proposed rewrites are correct. Add a fifth
- **yang-mills-C-049** [major, conf 85, L2] `Papers/yang-mills/index.html:1422, :1432 (§11), :1638 (refs); refs.bib:201-213 eriksson_master_` · **partially** / novel / fix_ok  
  "The Master Map is Lluis Eriksson's A 29-test audit for constructive 4D Yang-Mills mass gap, viXra:2602.0117v2 [Eriksson 2026], dated February 2026 ... grouped into five papers (Pa  
  ↳ evidence: WebFetch https://vixra.org/abs/2602.0117 -> 'Advancing U.S. Public Health Surveillance ...' by Satyadhar Joshi (v1, 21 Feb 2026) — not Eriksson. The companion repo README (raw.githubusercontent.com/ll  
  ↳ fix: Cite the GitHub repository (with commit hash) as the primary source, quote the repo's own title for the Master Map, drop the viXra identifier unless it resolves, and reph  
  ↳ **verifier:** Confirmed on the identifier and title; drop the 'Papers 86-90' clause from the finding and from the fix -- the paper reproduces its source's own wording there and narrowing it would be an over-correction. Corrected fix: cite the GitHub repository with a commit

### yang-mills__literature — 21 findings (3 critical, 6 major, 8 minor, 4 enhancement)

- **yang-mills-L-001** [critical, conf 97, L1] `Papers/yang-mills/refs.bib entry balaban_1989 (doi field); served index.html References 'Balaba` · **confirmed** / novel / fix_ok  
  Balaban, T. (1989). Large field renormalization. II: localization, exponentiation, and bounds for the R operation. Communications in Mathematical Physics, 122, 355–392. doi:10.1007  
  ↳ evidence: curl https://api.crossref.org/works/10.1007/BF01237142 -> title 'On the newer trend of classification of dermatophytes', author Benedek, Tibor, Mycopathologia 4(1) 201-206, 1943. Crossref bibliographi  
  ↳ fix: Replace doi with 10.1007/BF01238433 in refs.bib, rebuild index.html and the dashboard bundle; add the DOI to the V0.3 revision-history list.  
  ↳ **verifier:** Unchanged in substance. Surfaces the fix must touch, verified by grep -rl 'BF01237142': Papers/yang-mills/refs.bib:324, Papers/yang-mills/index.html:1630, dashboard/src/assets/yang-mills-paper.js (single-line bundle; the deployed content). Not present in any o
- **yang-mills-L-002** [critical, conf 95, L1] `Papers/yang-mills/refs.bib entry pdg_2024; served References 'Particle Data Group, Workman, R. ` · **confirmed** / novel / fix_needs_change  
  Particle Data Group, Workman, R. L., Burkert, V. D., et al. (2024). Review of particle physics (2024 update). Progress of Theoretical and Experimental Physics, 2024(8), 083C01. doi  
  ↳ evidence: curl https://api.crossref.org/works/10.1093/ptep/ptae127 -> 'The Third Family Quark Mass Hierarchy and FCNC in the Universal Seesaw Model', Morozumi & Panuluh, PTEP 2024(9). The DOI resolves to an unr  
  ↳ fix: Decide which edition ParticleZooTest.lean actually draws from (check the file's own citations); cite it correctly: either 'Navas, S. et al. (Particle Data Group) (2024).   
  ↳ **verifier:** The finder left the edition open ('decide which edition ParticleZooTest.lean draws from'); the repo already answers it. PhysProof/Validation/ParticleZooTest.lean:14,32,45,58,84 all read 'S. Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024)'. So the determina
- **yang-mills-L-010** [critical, conf 95, L2] `Papers/yang-mills/refs.bib entry eriksson_master_map_2026; served index.html §11 (ymL.txt lines` · **confirmed** / novel / fix_ok  
  Eriksson, Ll. (2026). Master Map: a 29-test audit for constructive 4D Yang-Mills mass gap. viXra preprint 2602.0117v2.  
  ↳ evidence: WebFetch https://vixra.org/abs/2602.0117 -> 'Advancing U.S. Public Health Surveillance ...' by Satyadhar Joshi (v1 only, 2026-02-21): on the host the paper names, the ID resolves to an unrelated autho  
  ↳ fix: Split into two entries with the real titles, host ai.vixra.org, and version dates: eriksson_master_map_2026 -> ai.viXra:2602.0096v2 (navigation guide, 2026-07-07); erikss  
  ↳ **verifier:** Fix is right and should be extended with one fact the finder did not have. The 2602.0096 v2 abstract (2026-07-07, i.e. nineteen days BEFORE PhysProof V0.2) states that it 'explicitly withdraws any unconditional claims from the prior iteration' and 'frames the 
- **yang-mills-L-003** [major, conf 95, L1] `Papers/yang-mills/refs.bib entry brydges_federbush_1976; served References 'Brydges, D., & Fede` · **confirmed** / partially / fix_ok  
  Brydges, D., & Federbush, P. (1976). The cluster expansion in statistical mechanics. Communications in Mathematical Physics, 49, 233–246. doi:10.1007/BF01608967  
  ↳ evidence: WebFetch https://doi.org/10.1007/BF01608967 -> HTTP 404; curl https://api.crossref.org/works/10.1007/BF01608967 -> 404. Crossref bibliographic search returns the paper at DOI 10.1007/bf01608729 (CMP 4  
  ↳ fix: Replace doi with 10.1007/BF01608729; rebuild surfaces.  
  ↳ **verifier:** Unchanged. Surfaces: Papers/yang-mills/refs.bib:316, Papers/yang-mills/index.html:1632, dashboard/src/assets/yang-mills-paper.js. Closing this also discharges one of the five entries the s738 audit deferred, which is worth naming in the V0.3 revision note.
- **yang-mills-L-007** [major, conf 90, L2] `served index.html §7 axiom table, row os_reconstruction_with_mass_gap_and_nontriviality_axiom, ` · **confirmed** / novel / fix_ok  
  Bibliographic referent. Osterwalder & Schrader ...; Glimm & Jaffe ...; Nelson, J. Math. Phys. 14 (1973), 1373–1378.  
  ↳ evidence: Crossref search 'Nelson 1973 Journal of Mathematical Physics 14 1373' returns no Nelson article; the JMP 14 (1973) article ending on p.1373 is Chow, 'Wave propagation in a random lattice. II', pp. 136  
  ↳ fix: Replace with 'Nelson, E. (1973). Construction of quantum fields from Markoff fields. J. Funct. Anal. 12, 97–112. doi:10.1016/0022-1236(73)90091-8' (verify DOI on rebuild)  
  ↳ **verifier:** Unchanged in substance; the replacement DOI is verified correct. Autonomy L2 is right: the two Lean occurrences are inside docstrings/comments, not statements, so no Core-Principle-5 exposure. Surfaces: index.html:1044, drafts/07-axioms.tex:57, dashboard/src/a
- **yang-mills-L-011** [major, conf 88, L2] `served index.html §11 (ymL.txt line 679); drafts/10.5-eriksson.tex` · **confirmed** / novel / fix_ok  
  It packages a constructive proof programme for 4D SU(N) Yang-Mills as a sequence of 29 mechanical audit tests grouped into five papers (Papers 86–90 in Eriksson's numbering): latti  
  ↳ evidence: WebFetch of the ym-audit README: the 29 deterministic tests are organised into seven categories — original tests (9), core-chain tests covering Papers 86–90 (8), gauge proxy tests (3), infrastructure   
  ↳ fix: Rewrite: '29 deterministic tests in seven categories, of which eight core-chain tests track Papers 86–90 (…)'; move the five-stage description to the sentence about PhysP  
  ↳ **verifier:** Fix is right; narrow it. Keep 'Papers 86-90 in Eriksson's numbering' -- it matches the README's test prefixes. Change only the false structural claim: '29 deterministic tests in seven categories, of which eight core-chain tests carry the Papers 86-90 prefixes'
- **yang-mills-L-012** [major, conf 90, L2] `served index.html §6.6 'What is unique about PhysProof's Stone's theorem' (ymL.txt line 360); d` · **confirmed** / novel / fix_needs_change  
  Mathlib has Stone's theorem for bounded self-adjoint operators (which is essentially the matrix exponential), and partial scaffolding for the unbounded case via projection-valued m  
  ↳ evidence: At the project's pin (lake-manifest.json: mathlib v4.30.0-rc1): `grep -rnw Stone .lake/packages/mathlib/Mathlib` hits only Stone's separation theorem, Banach–Stone and Stone's Boolean-algebra papers —  
  ↳ fix: Replace with: 'Mathlib (v4.30.0-rc1) has the exponential map selfAdjoint.expUnitary in a C*-algebra but no Stone theorem in either direction and no projection-valued-meas  
  ↳ **verifier:** Confirmed, but the replacement wording over-corrects in the other direction and should be tightened. Mathlib at the pin DOES carry the continuous functional calculus and the spectral/diagonalization theorem for compact and finite-dimensional self-adjoint opera
- **yang-mills-L-013** [major, conf 93, L2] `served index.html §8 charter layers (ymL.txt lines 585-587, 593: Layer 3 'Minlos's theorem … Ne` · **confirmed** / partially / fix_needs_change  
  Layer 3 — Measure theory on infinite-dimensional spaces … Minlos's theorem … New build. Layer 4 — … the free scalar field of mass m > 0 as a Gaussian measure on S'(R^4) with covari  
  ↳ evidence: arXiv search (fetched https://arxiv.org/search/?query=Osterwalder-Schrader+Lean): Douglas, Hoback, Mei, Nissim, 'Formalization of QFT', arXiv:2603.15770 (16 March 2026) formalises in Lean 4/Mathlib th  
  ↳ fix: Cite arXiv:2603.15770 and OSforGFF v3.2 in §8; relabel Layers 3/4 'Port with attribution (OSforGFF; toolchain ≥ 4.33 required)' and Layer 10 'Partial: extend / port'; add  
  ↳ **verifier:** Handled 'partially' rather than novel: the REPO already knows. META/osforgff-audit-2026-08-26.md is a full audit of OSforGFF v3.2 (D5 of prop-2026-08-26-001, approved by Mischa at s888, 'audit-then-port'), and PhysProof/Analysis/Measure/Cylindrical.lean:24-45 
- **yang-mills-L-015** [major, conf 88, L2] `served index.html §1 (ymL.txt line 36: 'no human-verified construction of a non-trivial 4-dimen` · **confirmed** / novel / fix_ok  
  No human-verified construction satisfying the Wightman or Haag-Kastler axioms exists for any nontrivial gauge theory in four dimensions … no piece of the existing literature comes   
  ↳ evidence: arXiv search (fetched) + WebFetch https://arxiv.org/abs/2606.19362: Faizal & Shabir, 'Reflection-Positive Construction of a Four-Dimensional SU(N) Yang-Mills Theory with Mass Gap and Confinement', sub  
  ↳ fix: Add to §8 (and the §11 audit-lenses paragraph) one paragraph: name Faizal–Shabir 2026 as an unverified published claim; state that the paper's DAG gives a mechanical chec  
  ↳ **verifier:** Fix is right AND correctly restrained -- keep it that way. The finding does NOT claim the paper's sentences are false, and the fix must not be written as a retraction: 'no human-verified construction ... exists' remains defensible because community verificatio

### bootstrap__core — 26 findings (1 critical, 14 major, 9 minor, 2 enhancement)

- **bootstrap-C-003** [critical, conf 99, L2] `Papers/bootstrap/index.html:691 (§6.3 The Landauer bridge)` · **confirmed** / partially / fix_needs_change  
  "The Bootstrap pillar inherits this validation through the ThermoBitsTest entry in PhysProof/Validation/ThermoBitsTest.lean (the information-thermodynamics Triangle's empirical ver  
  ↳ evidence: `ls PhysProof/Validation/` has no ThermoBitsTest.lean; `git log --all -- PhysProof/Validation/ThermoBitsTest.lean` returns nothing (never existed at any commit); `grep -rn ThermoBitsTest` over .lean/.  
  ↳ fix: Cite the real anchors: `PhysProof/Validation/LandauerTest.lean` (Bérut 2012 Measurement) and `PhysProof/Foundations/InformationThermodynamics/ThermoTriangle.lean` (kT ln   
  ↳ **verifier:** Cite PhysProof/Validation/LandauerTest.lean (Berut 2012 Measurement, landauer_erasure_berut: value 1.02, uncertainty 0.07, unit 'kT ln 2') and PhysProof/Foundations/InformationThermodynamics/ThermoTriangle.lean. Severity 'critical' is CORRECT and if anything u
- **bootstrap-C-001** [major, conf 98, L2] `Papers/bootstrap/index.html:128 (scope statement), :316 (§1), :587-606 (§5.4 s738 correction ba` · **confirmed** / partially / fix_needs_change  
  "#print axioms it_from_bit returns Lean 4's standard trio (propext, Quot.sound, Classical.choice) plus 23 per-declaration native_decide axioms from the bitmap chain in GapCorrectne  
  ↳ evidence: Lean probe (lake env lean, this session): `#print axioms PhysProof.it_from_bit` -> [propext, Classical.choice, Quot.sound]; same for PhysProof.gapDetectorUnary_correct. ItFromBit.lean:357-363 carries   
  ↳ fix: Replace every axiom-closure statement with the observed HEAD output: `it_from_bit depends on axioms: [propext, Classical.choice, Quot.sound]` — pure kernel, no native_dec  
  ↳ **verifier:** Replace the axiom-closure sentences with the HEAD output (pure trio) and cite assert_pure_kernel at ItFromBit.lean:362 as the build invariant; re-aim §5.4 as 'the trust boundary that was on the capstone path until s787, and the one that remains on the bitmap p
- **bootstrap-C-002** [major, conf 97, L2] `Papers/bootstrap/index.html:339 (§2 C1), :381 (§3.0 'Reading the verdicts'), :443 (§3.5), :451 ` · **confirmed** / partially / fix_needs_change  
  "§5 ... discloses the single transitive sorryAx that enters via the bitmap native_decide chain" (L339); "the assert_no_sorry regression check at GapCorrectness.lean:657 is commente  
  ↳ evidence: `grep -c sorryAx Papers/bootstrap/index.html` = 27 (bundle also 27). Only §5.4 carries the s738 correction banner (L587); §2, §3, §6 and §10 still assert the sorryAx as fact with no marker. GapCorrect  
  ↳ fix: Global pass: delete every 'single transitive sorryAx' / 'commented-out guard at GapCorrectness.lean:657' sentence (L339, L381, L443, L451, L502, L566, L568, L610-630, L70  
  ↳ **verifier:** State once: the capstone path is kernel-pure (probe + assert_pure_kernel ItFromBit.lean:362); eleven assert_no_sorry guards active at GapCorrectness.lean:674-684; the native_decide boundary now lives only on gapDetectorBitmap_correct and the five frame checks.
- **bootstrap-C-004** [major, conf 95, L3] `Papers/bootstrap/index.html:175 & :313 (fig caption: 'the named boundary is itself a proved the` · **confirmed** / novel / fix_needs_change  
  "theorem spectral_gap_undecidable at PhysProof/Targets/SpectralGapUndecidability.lean:560 and its honest companion spectral_gap_halting_reduction_unconditional at line 927 formalis  
  ↳ evidence: SpectralGapUndecidability.lean:588-597: `spectral_gap_undecidable (encode : Code → LatticeHamiltonianDesc) (h_comp : Computable encode) (h_halting : ∀ c, (eval c 0).Dom ↔ ¬(encode c).hasSpectralGap) :  
  ↳ fix: Say exactly: `spectral_gap_undecidable` is a conditional-form theorem (kernel-pure) reducing an ASSUMED CPGW encoding to Mathlib's `halting_problem`; the encoding is axio  
  ↳ **verifier:** Keep the substantive finding: no declaration concludes ¬ComputablePred hasSpectralGap unconditionally, and the 'honest companion' pairing at L345 is mismatched (the companion is of the halting-REDUCTION, not of undecidability). Drop the L313 site (already hedg
- **bootstrap-C-005** [major, conf 97, L2] `Papers/bootstrap/index.html:829 (§8.2), :950 (§10 'The LHV deflection's honest companion is ope` · **confirmed** / novel / fix_ok  
  "The honest companion — an unconditional it_from_bit_not_LHV_unconditional stating the conjunction without taking the two facts as hypotheses — is named-open at HEAD" (L829); "The   
  ↳ evidence: PhysProof/Targets/DigitalPhysicsBootstrap.lean:855-877: `theorem it_from_bit_not_LHV_unconditional : (∃ spec prog fuel, bfRunOnInput prog (encodeUnary spec) fuel = some [if hasGap spec then 1 else 0])  
  ↳ fix: State that the unconditional companion is PROVED (s450), kernel-pure, with the explicit witnesses (empty spectrum, gapDetectorUnaryAST, fuel 1200) and `bells_theorem`; no  
  ↳ **verifier:** As proposed. Add: the in-file docstring (DPB:838-850) already narrates the s448->s450 reformulation, so the paper can quote it. Surfaces: index.html L829/L950/L961 + drafts/08-bell.tex, drafts/10-witness-depth-limits.tex, drafts/11-conclusion.tex + dashboard/s
- **bootstrap-C-006** [major, conf 95, L2] `Papers/bootstrap/index.html:828 (§8.2)` · **confirmed** / novel / fix_ok  
  "theorem it_from_bit_not_LHV at Targets/DigitalPhysicsBootstrap.lean:699 takes two hypotheses — the gap-detector correctness hypothesis h_bf (a corollary of it_from_bit) and the no  
  ↳ evidence: DigitalPhysicsBootstrap.lean:793-800: `h_bell : ¬ ∃ model : LocalHiddenVariableModel, ∀ a b, model.correlation a b = quantumCorrelation_singlet a b` where a b range over ℕ (correlation : ℕ → ℕ → ℝ). B  
  ↳ fix: Rewrite: 'h_bell is stated in a universal-over-ℕ-angle-index form that bells_theorem does NOT discharge (the CHSH violation lives at irrational angles); the conditional t  
  ↳ **verifier:** As proposed, with the location fixed to L827. Note the paper cites BellTheorem's path correctly (Physics/Quantum/), only its line numbers drift (224/299/349 -> 242/317/367, see C-013).
- **bootstrap-C-007** [major, conf 95, L2] `Papers/bootstrap/index.html:415 (§3.4 Turing completeness), :343 (§2 C2 'the Turing-completenes` · **confirmed** / novel / fix_needs_change  
  "brainfuck_simulates_register_machine_from_zero at line 4336: for every register machine rm and every fuel budget n, the BF program compile(rm) executed from the initial BF state p  
  ↳ evidence: TuringComplete.lean:4383-4399 actual statement: hypotheses (rm) (fuel) (sₙ) (hrun : rmRun rm (rmInitialState _) fuel = some sₙ) (hSmall : rm.instructions.length ≤ 256) (hWfInc) (hWfPC) (hWfDec) (hTrac  
  ↳ fix: Describe the theorem as 'halting preservation under compilation: for a well-formed RM (≤256 instructions, well-formed register indices, small-register trace) that halts f  
  ↳ **verifier:** Describe it as halting preservation under compilation for well-formed halting RMs, and demote 'proves Turing-completeness of the language' (L316, L343) to 'the halting half of a Turing-completeness argument'. Split the finding: prose fix L2; the mkBFState stre
- **bootstrap-C-008** [major, conf 96, L2] `Papers/bootstrap/index.html:684-689 (§6.3 The Landauer bridge)` · **confirmed** / novel / fix_ok  
  "at line 454 lifts this to the kernel-bridge theorem landauer_bridge: a kernel computation of n steps on a physical substrate at temperature T > 0 requires energy at least landauer  
  ↳ evidence: DigitalPhysicsBootstrap.lean:511-514: `theorem landauer_bridge (computation : KernelComputation) (T : ℝ) (hT : 0 < T) (hne : 0 < computation.steps) : 0 < landauerBound computation.steps T hT := landau  
  ↳ fix: State it as: 'landauer_bridge shows the Landauer bound n·T·ln2 is strictly positive for any nonempty kernel computation at T>0 — a sanity lemma; the physical claim that a  
  ↳ **verifier:** As proposed. The finder's pointer to §6.2's all_reductions_are_physical paragraph as the right tone is apt. Same three surfaces (index.html, drafts/06-extensions.tex, bundle).
- **bootstrap-C-009** [major, conf 95, L2] `Papers/bootstrap/index.html:928 (§10.1), :326 (§1), :481 (§4)` · **confirmed** / novel / fix_ok  
  "bit_implies_it_unconditional at Targets/ItFromBitBridge.lean:570 (session 258) is the reverse-direction bridge from BF output to spectral gap; at the declared witness it composes   
  ↳ evidence: ItFromBitBridge.lean:678-697 actual signature: `(T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) (E : SpectralMeasure T hsa) (hgap : ∃ Δ₀ : ℚ, 0 < Δ₀ ∧ ∀ spec : RationalSpectrum, 0 ∈ spec → (∃ e ∈ sp  
  ↳ fix: Describe the actual statement: 'given a self-adjoint T with spectral measure E whose support is the spectrum, a uniform rational gap Δ₀ on every embedded rational spectru  
  ↳ **verifier:** State the actual six hypotheses (hrat_in_spec — no irrational-only spectral pockets near 0 — is the sharpest one) and note at L326 that the reverse bridge is sorry-free but not axiom-free. Two independent errors ride along at the disclosure sites: the axiom's 
- **bootstrap-C-010** [major, conf 93, L2] `Papers/bootstrap/index.html:126 (dateline '1 in-scope L3 axiom'), :128, :134, :313, :328, :345,` · **confirmed** / novel / fix_ok  
  "three named L4 physics-extended axioms" (passim); "the axiom-stratification tooling (python3 scripts/axiom-stratification.py) classifies all three at level L4 (frontier-research)"  
  ↳ evidence: .axiom-stratification.json (the artifact §9 L892 cites as source of truth) at HEAD: cubitt_perez_wolf_encoding level 2; cubitt_perez_wolf_encoding_computable level 2; cubitt_perez_wolf_encoding_haltin  
  ↳ fix: Replace 'L4 physics-extended' with 'L2 mathlib-debt (in-house build queue)' for the CPGW trio and the private finite-lattice axiom, and 'L3' with 'L2' for the spectral-me  
  ↳ **verifier:** As proposed. Surfaces: 'L4' also appears in six drafts (.tex) files — 01-introduction, 02-contributions (x2), 04-classifier, 07-boundary, 09-reproducibility, 11-conclusion — plus the served bundle. Prefer regenerating from `python3 scripts/axiom-stratification
- **bootstrap-C-011** [major, conf 92, L2] `Papers/bootstrap/index.html:320 (§1), :345 (C3), :789 (§7.4 Retirement plan), :963 (§11)` · **partially** / novel / fix_needs_change  
  "the retirement plan is a paragraph in docs/YANG-MILLS-CONSTRUCTION.md naming a target file and a rough line-of-code estimate" (L320); "co-retire as a single piece of Layer-12 in-h  
  ↳ evidence: `grep -n -i 'cubitt\|CubittPerezWolf' docs/YANG-MILLS-CONSTRUCTION.md` → no hits; Layer 12 there (line 447) is '### Layer 12 — Lattice gauge theory'. The only in-repo retirement text naming Foundation  
  ↳ fix: Cite MathLibDebt.lean:385-396 as the retirement-plan location; drop 'Layer 12' (or say the CPGW piece is outside the 15-layer YM stack and sits in the ItFromBit build que  
  ↳ **verifier:** Keep only: cite MathLibDebt.lean:385-396 as the retirement-plan location (L320), and note the charter itself does not name CPGW. Keep 'Layer 12' (sourced at MathLibDebt.lean:394). Keep the L963 native_decide horizon but rescope it to the bitmap pipeline and sa
- **bootstrap-C-012** [major, conf 90, L2] `Papers/bootstrap/index.html:175 (§1 'no yellow tile'), :200 & :304-311 (Figure 1 legend: genuin` · **confirmed** / novel / fix_ok  
  "Of the 31 in-scope nodes, 30 are green ... There is no yellow tile, no orange tile, and no red tile inside the pillar's scope" (L175) vs "The classifier verdict for the unconditio  
  ↳ evidence: By the paper's own legend (L175: yellow = axiom-discharged) the CPGW cluster it admits is axiom-discharged must be yellow, yet the SVG draws it green (L270-272 'CPGW undecidability (§7) 1 node', fill   
  ↳ fix: Regenerate Figure 1 from HEAD .sorry-db with the node list printed in the caption (names, not counts), colour the CPGW companion and finite_lattice_gap_decidable yellow,   
  ↳ **verifier:** As proposed, plus one counter-fact the finder missed that must not be papered over: .sorry-db classifies spectral_gap_halting_reduction_unconditional as GENUINE, not axiom_discharged, so §1 ('no yellow tile'), §7.6 ('the verdict is axiom-discharged'), §9's tab
- **bootstrap-C-013** [major, conf 99, L1] `Papers/bootstrap/index.html — every `File.lean:NNN` citation (≈60 sites; 11× 'ItFromBit.lean:32` · **confirmed** / partially / fix_ok  
  e.g. "it_from_bit at PhysProof/Foundations/ItFromBit/ItFromBit.lean:328" (L128 and 10 more); "gapDetectorUnary_correct at GapCorrectness.lean:325" (×5); "spectral_gap_undecidable .  
  ↳ evidence: grep -n at HEAD (stated→actual): ItFromBit.lean it_from_bit 328→323, FiniteSpectrumHasGap 159→154, hasGap_iff 239→234, hasGap_extract 208→203, #print axioms 348→345, proof body 333–344→328–339; GapCor  
  ↳ fix: Cite declaration names plus a pinned commit SHA; if line numbers are kept, generate them with a pre-publication resolver (extend scripts/lint-name-existence.py or add scr  
  ↳ **verifier:** As proposed. Two additions: (i) the recommended resolver still does not exist — scripts/resolve-paper-linerefs.py is absent; scripts/lint-name-existence.py (the s738 follow-up) catches fabricated names/paths but not line drift, so BS-05's structural recommenda
- **bootstrap-C-014** [major, conf 97, L1] `Papers/bootstrap/index.html:409 (§3.3 Register machine + compiler)` · **confirmed** / novel / fix_needs_change  
  "The syntactic compatibility lemma compile_eq at line 169 establishes that the compiled BF program's instruction list is the concatenation of the per-instruction blocks in source o  
  ↳ evidence: `grep -n compile_eq PhysProof/Foundations/ItFromBit/Compiler.lean` → no hits. `grep -rn 'theorem compile_eq'` → PhysProof/Foundations/ItFromBit/TuringComplete.lean:214. Compiler.lean:169 is `def bfSpl  
  ↳ fix: Cite `compile_eq` at TuringComplete.lean:214 (and check its actual statement — `compile rm = [.increment, .loop (compileLoopBody rm)]`-shaped per its use at TuringComplet  
  ↳ **verifier:** (i) The fix must also correct index.html:449, which repeats the identical wrong gloss ('compile_eq reduces the compiled BF program to the concatenation of per-instruction blocks by structural induction on RM programs') — the real proof is `simp [compile, compi
- **bootstrap-C-022** [major, conf 85, L2] `Papers/bootstrap/index.html:123 (subtitle), :134 (abstract), :173 ('the underlying claim has ne` · **confirmed** / novel / fix_needs_change  
  "Wheeler's 'It from Bit' is now a Lean 4 theorem" / "is no longer philosophy — it is, at the declared depth, a sorry-free Lean 4 theorem"  
  ↳ evidence: The kernel-checked content (ItFromBit.lean:323-339) is: for spec : List Nat, `(∃ Δ, 0 ∈ spec ∧ Δ ≥ 2 ∧ (∀ e ∈ spec, e = 0 ∨ Δ ≤ e) ∧ (∃ e ∈ spec, Δ ≤ e)) ↔ bfRunOnInput gapDetectorUnaryAST (encodeUnar  
  ↳ fix: Abstract/§11: 'a machine-checked correctness theorem for a 102-instruction Brainfuck decision procedure on integer-valued finite spectra, offered as a formal reading of I  
  ↳ **verifier:** FIX NEEDS CHANGE on the supporting argument, not the conclusion. The finder writes 'any decidable predicate on finite data is decided by some BF program (the paper's own §3.4 Turing-completeness framing)' — but the same finder refuted that framing in C-007: Tu

### bootstrap__literature — 19 findings (1 critical, 5 major, 8 minor, 5 enhancement)

- **bootstrap-L-002** [critical, conf 95, L2] `Papers/bootstrap/refs.bib entry boyer_moore_1994; index.html:938 and :987 ('Boyer & Moore 1994'` · **confirmed** / already_handled / fix_ok  
  Boyer, R. S., & Moore, J. S. (1994). ACL2: an industrial strength version of Nqthm. Proceedings of the Eleventh Annual Conference on Computer Assurance (COMPASS '96), 23-34.  
  ↳ evidence: The paper 'ACL2: An Industrial Strength Version of Nqthm' is by Matt Kaufmann and J Strother Moore, COMPASS '96 (Eleventh Annual Conference on Computer Assurance), Gaithersburg MD, June 1996, pp. 23-3  
  ↳ fix: Replace with @inproceedings{kaufmann_moore_1996, author={Kaufmann, M. and Moore, J S.}, title={{ACL2}: An industrial strength version of {Nqthm}}, booktitle={Proceedings   
  ↳ **verifier:** Severity corrected from 'critical' to 'major' -- it is a bibliographic misattribution in an unpublished predraft affecting no kernel-checked claim, and it duplicates the already-filed BS-02. Cite META/papers-accuracy-audit-2026-07-26.md BS-02 in any repair com
- **bootstrap-L-001** [major, conf 92, L2] `Papers/bootstrap/drafts/08-bell.tex (subsection 'The objection'); index.html:819; refs aspect_1` · **confirmed** / novel / fix_ok  
  Quantum mechanics predicts and experiment confirms [Aspect, Dalibard & Roger 1982; Hensen et al. 2015] the Tsirelson value S = 2*sqrt(2) ~ 2.83.  
  ↳ evidence: Neither cited experiment measured the Tsirelson value. Hensen et al. 2015 (Nature 526, 682) report S = 2.42 +/- 0.20 (CHSH), a violation of the classical bound 2, not a confirmation of 2.83 (2.83 is ~  
  ↳ fix: Rewrite: 'Quantum mechanics predicts S = 2*sqrt(2) ~ 2.83 (the Tsirelson bound); experiment violates the classical bound |S| <= 2 -- Aspect et al. 1982 by 5 s.d. in the C  
  ↳ **verifier:** Same defect, same severity (major), same autonomy (L2 -- bootstrap is a non-gated predraft, no Lean statement touched). Two corrections to the finder's fix text: (1) name the Aspect 1982 inequality as the generalized Clauser-Horne-SHIMONY form S <= 0 with the 
- **bootstrap-L-003** [major, conf 95, L2] `Papers/bootstrap/drafts/07-boundary.tex; index.html:318, :349, :477 ('146-page Nature paper' / ` · **confirmed** / novel / fix_ok  
  This is Cubitt, Perez-Garcia, and Wolf's 2015 result, a 146-page Nature paper that reduces the halting problem to spectral-gap classification ...  
  ↳ evidence: The Nature paper (528, 207-211, doi:10.1038/nature16059) is 5 pages. The long proof is arXiv:1502.04573 'Undecidability of the Spectral Gap (full version)', whose current v5 comments say 150 pages and  
  ↳ fix: Say 'a 2015 Nature letter whose full proof (arXiv:1502.04573, ~150 pp.; published as Forum Math. Pi 10, e14, 2022) reduces...'. Add a @article{cpgw_2022_full, journal={Fo  
  ↳ **verifier:** Confirmed as stated; severity 'major' is right (it mis-describes the primary source of the paper's whole §7 boundary argument, on a live-served page). Two refinements: (1) the finder's location line names only the index.html hits -- add the three TeX sources d
- **bootstrap-L-005** [major, conf 88, L2] `Papers/bootstrap/drafts/06-extensions.tex Section 6.1 and the kernel_simulable_by_bf passages; ` · **confirmed** / novel / fix_needs_change  
  The Lean 4 kernel [Carneiro 2024] reduces every theorem in the type theory to sequences of five elementary moves: beta, delta, iota, zeta, eta ... The five rules [Carneiro 2024] ar  
  ↳ evidence: Lean4Lean (arXiv:2403.14064, fetched arxiv.org/html/2403.14064) describes definitional equality with beta, delta, eta, PLUS proof irrelevance, structure eta, unit eta, and call-by-value evaluation of   
  ↳ fix: (1) State: 'PhysProof's KernelReduction inductive abstracts five of the kernel's reduction rules (beta, delta, iota, zeta, eta); the actual kernel's definitional equality  
  ↳ **verifier:** Defect confirmed, severity major upheld, autonomy L2 correct (paper prose only). Required changes to the finding: (1) DELETE the invented quotation 'The remainder is left as future work' and replace it with the verbatim v3 wording 'a proof of correctness of pa
- **bootstrap-L-008** [major, conf 88, L2] `Papers/bootstrap/drafts/07-boundary.tex lines 152-156 and 272-276; index.html:747 and :789 ('Kn` · **confirmed** / novel / fix_needs_change  
  CPGW combine the Robinson tile machinery and the QPE circuit into a single frustration-free Hamiltonian and use Knabe-style [Knabe 1988] spectral-gap bounds for frustration-free sp  
  ↳ evidence: (1) Knabe 1988 is cited by neither version of CPGW. Crossref reference list of doi:10.1038/nature16059 (29 refs; `curl https://api.crossref.org/works/10.1038/nature16059` and grep 'Knabe') has no Knab  
  ↳ fix: Rewrite the third layer: 'CPGW combine the Robinson tiling with a Gottesman-Irani [FOCS 2009, doi:10.1109/FOCS.2009.22] translationally-invariant history-state Hamiltonia  
  ↳ **verifier:** Defect confirmed, severity major upheld. Corrections required. (1) EVIDENCE: full version has 95 references, not 73; and state plainly that CPGW's full version DOES cite Nachtergaele-Sims and Hastings-Koma -- the defect is the ROLE the paper assigns them ('the
- **bootstrap-L-009** [major, conf 93, L2] `Papers/bootstrap/refs.bib muller_1993; index.html:385 and reference entry 'Müller, U. (1993). B` · **confirmed** / novel / fix_needs_change  
  Müller, U. (1993). Brainfuck: an eight-instruction Turing-complete programming language. Original language specification, Zürich. The smallest Turing-complete imperative language i  
  ↳ evidence: No document with this title exists. Brainfuck was released by Urban Müller on 1993-06-09 as the Aminet package dev/lang/brainfuck-2.lha ('Short: 240 byte compiler. Fun, with src. OS 2.0'; contents: re  
  ↳ fix: Replace with @misc{muller_1993, author={Müller, U.}, title={brainfuck-2.lha: 240 byte compiler}, howpublished={Aminet, dev/lang/brainfuck-2, released 1993-06-09, \url{htt  
  ↳ **verifier:** Defect confirmed, severity major upheld, autonomy L2 correct. THREE required changes to the fix. (1) The replacement bib entry is right and should be used, but its `title` should be the artefact's own short description as Aminet prints it -- '240 byte compiler

### gup__core — 35 findings (1 critical, 16 major, 17 minor, 1 enhancement)

- **gup-C-09** [critical, conf 92, L2] `Papers/gup/index.html:624 (also 408)` · **confirmed** / novel / fix_ok  
  "the 16-dimensional chiral spinor of Spin(10) has A = 0 in any of its triangle diagrams because the cubic Casimir of a real or pseudoreal representation vanishes identically"; line  
  ↳ evidence: The 16 of Spin(10) is a COMPLEX representation (16 and 16-bar are inequivalent; that is exactly why Spin(10) is a chiral GUT and why the paper's own conjunct 5 decomposes 16 = 10 ⊕ 5̄ ⊕ 1 with distinc  
  ↳ fix: Replace both explanations with: 'A(16) = 0 because so(10) has no independent cubic symmetric invariant (SO(N) is anomaly-safe for all N ≠ 6; Georgi 1982 Ch. 29; Bilal 200  
  ↳ **verifier:** [major, not critical -- prose only, no kernel claim is affected, but it is the single most referee-visible sentence in the paper] index.html:408 and :624 each give a WRONG reason for A(16)=0: 'triality symmetry of Spin(8)' and 'the cubic Casimir of a real or p
- **gup-C-01** [major, conf 98, L2] `Papers/gup/index.html:108,195,363,414,441,450,459,498,506,626,665,698,729,759,803,845,854,863,8` · **partially** / already_handled / fix_ok  
  Every `file:line` anchor the paper prints, e.g. `anomaly_cancels_su5 at PhysProof/Physics/GUT/AnomalyCancellation.lean:199`, `grand_unified_proof_su5_unconditional at line~572`, `b  
  ↳ evidence: All names exist but no cited line resolves at HEAD. `grep -n` results: AnomalyCancellation.lean: anomaly_cancels_su5 :237 (paper 199), gravitational_anomaly_cancels :282 (235), ' :293 (246), anomaly_c  
  ↳ fix: Either pin the paper to an explicit commit hash on the title page (the dateline promises one; none is printed) and say every `:NNN` is relative to it, or regenerate all a  
  ↳ **verifier:** [major, drift not fabrication] Papers/gup/index.html prints ~103 `file:NNN` / `line~NNN` anchors that were correct at commit bd41197fb (2026-05-11) and resolve nowhere at HEAD (drift +14 to -194 lines), while the paper's dateline and 30+ body sentences say 'at
- **gup-C-02** [major, conf 97, L2] `Papers/gup/index.html:197,371,423,527,964-966,1220,1263,1265` · **confirmed** / novel / fix_ok  
  "The Higgs blocker lives in PhysProof/Physics/GUT/SymmetryBreaking.lean: a real file (32 kB) with 8 open sorrys gating stabilizer_is_standard_model"; "assert_no_sorry guards at lin  
  ↳ evidence: `grep -n sorry PhysProof/Physics/GUT/SymmetryBreaking.lean | grep -v assert_no_sorry` -> only the comment at :758 ("Sorry regression guards"); the 8 `sorry` tokens in the file are 7 `assert_no_sorry`   
  ↳ fix: Rewrite §1/§2/§3.3/§4/§7 Blocker #1/§11/§12 to record that the Higgs orbit analysis LANDED (stabilizer_is_standard_model proved, kernel-pure) and move the orange Higgs ti  
  ↳ **verifier:** [major] Papers/gup/index.html:197,423,527,371 say SymmetryBreaking.lean 'carries 8 sorry tokens that gate stabilizer_is_standard_model' and 'assert_no_sorry is disabled at lines 725 and 743'. At HEAD the file has ZERO sorry terms, stabilizer_is_standard_model 
- **gup-C-03** [major, conf 96, L2] `Papers/gup/index.html:197,371,432,527,972-974,1220,1263,1265` · **confirmed** / novel / fix_ok  
  "The β-function blocker lives in PhysProof/Physics/GUT/CouplingUnification.lean: a real file (12 kB) with zero sorrys at HEAD ... but no unification capstone Δα⁻¹(M_GUT)=0 at one s  
  ↳ evidence: HEAD CouplingUnification.lean is 25,572 bytes (paper 12 kB), last touched 2026-08-30, and declares the s708 unification theorems `sm_couplings_do_not_unify` (:443), `mssm_couplings_do_not_unify_exactl  
  ↳ fix: Replace §3.4/§7 Blocker #2 with the landed content: the kernel-checked non-unification theorems (one-loop, PDG inputs) and the MSSM crossing-scale agreement; reframe the   
  ↳ **verifier:** [major] Papers/gup/index.html:197,432,527 and §7 Blocker #2 describe CouplingUnification.lean as '12 kB, zero sorrys, but no unification capstone declared -- the blocker is in capstone-stating'. At HEAD the file is 25,572 B and declares `unification_condition`
- **gup-C-04** [major, conf 95, L2] `Papers/gup/index.html:197,371,527,663,667,978-982,1220,1252,1263` · **confirmed** / novel / fix_needs_change  
  "The noSmallSubgroups field remains sorry'd there (topology mismatch blocker), so it propagates here as 1 sorry per instance"; "only the SU(n) → Matrix.specialUnitaryGroup topology  
  ↳ evidence: `grep -n sorry PhysProof/Targets/GrandUnification.lean` -> no sorry token (only prose at :56,:180-181); `grep -n sorry PhysProof/Algebra/LieGroup/CompactSimple.lean` -> zero sorry tokens (docstring :2  
  ↳ fix: State that the noSmallSubgroups field is kernel-proved for SU(n) at HEAD and that blocker #3 survives only as a ledger status; fix the quoted docstring in GrandUnificatio  
  ↳ **verifier:** [major] Papers/gup/index.html:663-667,527,197 assert the noSmallSubgroups field 'remains sorry'd ... propagates here as 1 sorry per instance', quoting a stale docstring at Targets/GrandUnification.lean:178-181. At HEAD the field is kernel-proved for SU(n) (Gra
- **gup-C-05** [major, conf 97, L2] `Papers/gup/index.html:120,133,185-187,357,379,568,574,588,958,1137-1150,1169,1261 and Papers/RE` · **confirmed** / novel / fix_ok  
  "The pillar verdict at HEAD is BLOCKED (3 blocker(s)), exit 0" (abstract; repeated ~8 times); §5: "the same exit-code convention (0 on SHAPED, 1 on BLOCKED)"; §10: "Exit code is 0   
  ↳ evidence: Ran `python3 scripts/release-audit.py --pillar gup` at HEAD: `Verdict: BLOCKED (1 blocker(s))`, only `[mathlib_pr] noSmallSubgroups_gleason_yamabe`, and `exit=1`. Script scripts/release-audit.py:417 `  
  ↳ fix: Print the HEAD verdict verbatim (`BLOCKED (1 blocker(s))`, exit 1) or pin a commit; delete the 'exit 0' claims and the self-contradictory sentence at 1150; update Papers/  
  ↳ **verifier:** [major] The paper's headline reproducibility claim is false in both halves. (a) COUNT: `release-audit.py --pillar gup` at HEAD returns BLOCKED (1 blocker(s)) -- higgs_mechanism and beta_function_coupling_unification are no longer listed (their referent theorem
- **gup-C-06** [major, conf 96, L2] `Papers/gup/index.html:133,353,369,833-837,952,1222,1196` · **confirmed** / already_handled / fix_ok  
  "eleven named-open axioms in scope (7 at L3 mathlib-debt, 4 at L4 physics-extended)"; §7: "A HEAD enumeration via grep -rnE \"^(private |noncomputable )?axiom \" over these two pat  
  ↳ evidence: Running the paper's own grep at HEAD returns TWELVE hits: the eleven listed plus `PhysProof/Physics/GUT/AnomalyCancellation.lean:362:axiom Spin10SpinorAnomalyFreeHolds.placeholder` (added s647). `.axi  
  ↳ fix: Recount to 12 = 1 L2 + 6 L3 + 5 L4; add a row for Spin10SpinorAnomalyFreeHolds.placeholder (referent Georgi 1982 Ch. 29 / Bilal §5; retirement: in-house Spin(2n) represen  
  ↳ **verifier:** Duplicate of GP-02 (META/papers-accuracy-audit-2026-07-26.md:212). Still live and still unamended at HEAD: Papers/gup/index.html:125,133,353,369,833,835,837,952,1222 say 'eleven axioms = 7 L3 mathlib-debt + 4 L4'; HEAD gives twelve = 1 L2 + 6 L3 + 5 L4 per .ax
- **gup-C-08** [major, conf 97, L2] `Papers/gup/index.html:414,500,519,624,630,717,727,731` · **confirmed** / novel / fix_ok  
  "anomaly_cancels_spin10_spinor (line~282, A(16)=0 by definitional unfolding)"; classifier table: `anomaly_cancels_spin10_spinor | done | genuine`; "Both theorems are sorry-free, bo  
  ↳ evidence: HEAD AnomalyCancellation.lean:369-370: `theorem anomaly_cancels_spin10_spinor : Spin10SpinorAnomalyFreeHolds := Spin10SpinorAnomalyFreeHolds.placeholder` — an axiom-discharge against an opaque Prop (s  
  ↳ fix: Reclassify anomaly_cancels_spin10_spinor as axiom-discharged (L4 placeholder), update the displayed Lean of the Spin(10) companion, add the placeholder to §7 and to the §  
  ↳ **verifier:** [major] Papers/gup/index.html:414,500,519,624,630,717,731 present anomaly_cancels_spin10_spinor as sorry-free/genuine/'A(16)=0 by definitional unfolding'. Since s647 it is an axiom discharge: `theorem anomaly_cancels_spin10_spinor : Spin10SpinorAnomalyFreeHold
- **gup-C-10** [major, conf 97, L2] `Papers/gup/index.html:453,459,538-560 (headline text),771-801,1254` · **confirmed** / novel / fix_ok  
  Bootstrap companion displayed as `(∃ Δ_qcd : ℝ, 0 < Δ_qcd) ∧ ... (∃ (n : ℕ), n = 95) ∧ ...`, with physics meaning "a Brainfuck program of length 95 detects the Yang-Mills mass gap"  
  ↳ evidence: HEAD GrandUnification.lean:793-820 (s647 audit): conjunct 1 is the full SU(3) Wightman existential `∃ H_space ... qft.isNontrivial ∧ ∃ Δ_qcd, 0 < Δ_qcd ∧ qft.hasMassGap Δ_qcd`, conjunct 3 is `gapDetec  
  ↳ fix: Replace the displayed statements and §3.7/§6.6 prose with the s647 versions; state explicitly that the pre-s647 conjuncts 1 and 3 were inhabitation-only and were strength  
  ↳ **verifier:** [major] Papers/gup/index.html §6.6 (:771-805) and §3.7 (:453-459) display the pre-s647 conjuncts of grand_unified_bootstrap_unconditional -- `(exists Delta_qcd, 0 < Delta_qcd)` and `(exists n : N, n = 95)` -- and describe the latter as 'a Brainfuck program of 
- **gup-C-11** [major, conf 95, L3] `Papers/gup/index.html:602,673-691,696,1248 ; PhysProof/Targets/GrandUnification.lean:619-622,65` · **confirmed** / novel / fix_ok  
  "each companion states the same conclusion as a conditional-form headline but does not take the conclusion as a hypothesis"; displayed signature `theorem grand_unified_proof_su5_un  
  ↳ evidence: Conjunct 4 of the SU(5) 'unconditional' companion is conditional-form by the project's own definition (CLAUDE.md Core Principle 5: 'takes (hgap : G) and concludes ∃ x, G'): the symmetry-breaking equiv  
  ↳ fix: Paper: name conjunct 4 as conditional-form in §4/§6.3/§11.3. Lean (L3, statement change): drop the three binders from grand_unified_proof_su5_unconditional and discharge   
  ↳ **verifier:** [major, L3] Conjunct 4 of grand_unified_proof_su5_unconditional (GrandUnification.lean:619-622, :655) is conditional-form: the symmetry-breaking equivalence enters as the binder `f` and the conclusion re-packages it as `<v, hv, <f>>`. index.html:602 asserts th
- **gup-C-12** [major, conf 96, L2] `Papers/gup/index.html:604,628,700,731,761,819` · **confirmed** / novel / fix_ok  
  "The full axiom surface visible from #print axioms grand_unified_proof_spin10_unconditional comprises: the kernel classical-logic triple plus Spin10, Spin10.instGroup, Spin10.instT  
  ↳ evidence: .axiom-closure-census.json impure entries at HEAD: grand_unified_proof_spin10_unconditional -> [Spin10, Spin10.instCompactSimpleLieGroup, Spin10.instGroup, Spin10.instTopologicalSpace, Spin10SpinorAno  
  ↳ fix: Add compact_simple_classification, psu_simple_axiom and Spin10SpinorAnomalyFreeHolds.placeholder to the §6 dependency lists and to §7 (or a 'cross-pillar inherited axioms  
  ↳ **verifier:** [major] index.html:604,700,731,761,819 enumerate the `#print axioms` surface of the GUP capstones and omit three axioms that are actually in every closure. Kernel-verified at HEAD by `lake env lean` + `#print axioms`: `compact_simple_classification` (in su5/sp
- **gup-C-13** [major, conf 97, L2] `Papers/gup/index.html:1222,1254 vs 459,523,803-805` · **confirmed** / novel / fix_ok  
  §11: "The Bekenstein verification placeholder is load-bearing for §6.6 specifically — it is the axiom against which grand_unified_bootstrap_unconditional is discharged"; §11.3: "Th  
  ↳ evidence: §3.7 (line 459), §4 (523) and §6.6 (803-805) say the opposite — 'The BekensteinVerificationBoundHolds.placeholder axiom is not a dependency of the companion' — and HEAD census confirms: grand_unified_  
  ↳ fix: Rewrite lines 1222 and 1254 to say the placeholder is load-bearing for the conditional headline `grand_unified_bootstrap`, and that the companion replaces it with the flo  
  ↳ **verifier:** [major] index.html:1222 and :1254 (§11) assert that grand_unified_bootstrap_unconditional is discharged against BekensteinVerificationBoundHolds.placeholder; §3.7 (:459), §4 (:523) and §6.6 (:803-805) assert the opposite. Kernel-verified: the companion's closu
- **gup-C-14** [major, conf 98, L2] `Papers/gup/index.html:1218,1242-1254 vs 108,363,393,602` · **confirmed** / novel / fix_ok  
  §11.1: "The five sorry-free capstones of §6 cover anomaly cancellation, the suEquiv algebraic bridge, mass-gap universality, the SU(5) Georgi-Glashow capstone, and the grand unifie  
  ↳ evidence: §2 C2, §3 (line 393) and §6 (602, 638, 665) repeatedly state that suEquiv is scaffolding NOT a capstone and that the five are anomaly_cancels_su5 + four _unconditional companions (SU(5), Spin(10), uni  
  ↳ fix: Fix line 1218 to the §6 roster; retitle §11.3's suEquiv paragraph as a scaffolding note or drop it so five items are walked.  
  ↳ **verifier:** [major] §11.1 (index.html:1218) swaps the Spin(10) capstone for the suEquiv bridge in the five-capstone roster that :363, :393 and :602 all define the other way (and that :363/:602 explicitly exclude suEquiv from); §11.3 (:1242) announces 'five distinct ways' 
- **gup-C-15** [major, conf 95, L2] `Papers/gup/index.html:1009,1013 vs 179,338,466` · **confirmed** / novel / fix_ok  
  §8: "the GUP subgraph has fourteen open elements distributed across the graph: eleven yellow nodes for the named-open axioms and three orange-or-yellow nodes for the infrastructure  
  ↳ evidence: Figure 1 and §1/§3 state 5 yellow (4 L4 placeholders + Spin(10) tile), 3 orange, 1 red = 9 non-green of 19 nodes. The seven L3 Spin10-cluster axioms are not nodes in the figure at all. 'Eleven yellow   
  ↳ fix: Rephrase as 'eleven axioms plus three blockers = fourteen named-open items, of which Figure 1 renders nine as non-green tiles', or recount against HEAD.  
  ↳ **verifier:** [major] index.html:1009 conflates axioms with figure NODES: 'eleven yellow nodes for the named-open axioms and three orange-or-yellow nodes for the infrastructure blockers'. Figure 1 has five yellow tiles (:328-334 legend, :466 prose), not eleven; the seven L3
- **gup-C-16** [major, conf 96, L2] `Papers/gup/index.html:356,377,1063,1017,1113,1314 ; PhysProof/Validation/ParticlePhysics/GUTTes` · **confirmed** / novel / fix_ok  
  "the weak mixing angle from PDG 2024 [PDG 2024] (sin²θ_W(M_Z) = 0.23121 ± 0.00004 in MS-bar)"; "PDG 2024 [PDG 2024] reports the world average in the MS-bar scheme as sin²θ_W(M_Z) =  
  ↳ evidence: HEAD GUTTest.lean:211-214: `def weak_mixing_angle_pdg ... source := "PDG 2020 MS-bar scheme"; doi := "10.1093/ptep/ptaa104"` (the 2020 edition), with a docstring (:199-207) recording that 0.23121 ± 0.  
  ↳ fix: Either cite PDG 2020 (Zyla et al., PTEP 2020 083C01, doi 10.1093/ptep/ptaa104) for 0.23121, or (L3) refresh the Lean Measurement to 0.23129 ± 0.00004 and cite PDG 2024; f  
  ↳ **verifier:** [major] index.html:1063 and the code block at :1066-:1070 attribute sin^2(theta_W)(M_Z) = 0.23121 +- 0.00004 to PDG 2024 and display `source := "PDG 2024 MS-bar scheme"`. The Lean was corrected in the pass-28 provenance sweep: GUTTest.lean:213-217 now says PDG
- **gup-C-18** [major, conf 99, L1] `Papers/gup/index.html:1105` · **confirmed** / already_handled / fix_ok  
  "alpha_s_mz_tev_disjoint proves the measurement intervals at M_Z and 1 TeV are strictly disjoint (the M_Z upper edge of 0.1189 sits below the 1 TeV lower edge of 0.0829)".  
  ↳ evidence: python3: M_Z interval [0.1180−0.0009, 0.1180+0.0009] = [0.1171, 0.1189]; 1 TeV interval [0.0876−0.0047, 0.0876+0.0047] = [0.0829, 0.0923]. 0.1189 does not 'sit below' 0.0829; the disjointness holds be  
  ↳ fix: Rewrite: 'the 1 TeV upper edge 0.0923 sits below the M_Z lower edge 0.1171'.  
  ↳ **verifier:** Duplicate of GP-01 (META/papers-accuracy-audit-2026-07-26.md:204), which was fixed in the Lean docstring and explicitly deferred in the paper. Still live at index.html:1105: 'the M_Z upper edge of 0.1189 sits below the 1 TeV lower edge of 0.0829' asserts 0.118
- **gup-C-20** [major, conf 97, L2] `Papers/gup/index.html:399` · **confirmed** / novel / fix_ok  
  "For the SU(5) Georgi-Glashow embedding the homomorphism is (U, V, e^{iθ}) ↦ diag(e^{−2iθ/3} U, e^{iθ} V) ∈ SU(5), with kernel the discrete subgroup Z₆ generated by (ω²I₃, ω³I₂, ω)  
  ↳ evidence: The map is not well defined on U(1): e^{−2iθ/3} depends on θ mod 6π, not mod 2π, so it is not a function of e^{iθ} and not a homomorphism; and the stated generator is NOT in its kernel: python3 |e^{−2  
  ↳ fix: Write the embedding as (U, V, z) ↦ diag(z⁻² U, z³ V) with z ∈ U(1) (equivalently exponents (−2, 3) of the integer hypercharge character), then the stated Z₆ generator is   
  ↳ **verifier:** [major] index.html:399 writes the Georgi-Glashow embedding as (U, V, e^{i theta}) -> diag(e^{-2 i theta/3} U, e^{i theta} V). Fractional exponent: the map is not well defined on U(1) (theta only mod 6 pi), and the Z6 generator the same sentence states, (omega^

### gup__literature — 28 findings (2 critical, 13 major, 12 minor, 1 enhancement)

- **gup-L-001** [critical, conf 95, L2] `Papers/gup/refs.bib @article{pdg_2024} (journal=PTEP 2024(8) 083C01, doi=10.1093/ptep/ptae127, ` · **confirmed** / novel / fix_ok  
  Particle Data Group, Workman et al., 'Review of particle physics (2024 update)', PTEP 2024, 083C01, doi 10.1093/ptep/ptae127  
  ↳ evidence: curl https://api.crossref.org/works/10.1093/ptep/ptae127 -> 'The Third Family Quark Mass Hierarchy and FCNC in the Universal Seesaw Model', Morozumi T, Panuluh A, PTEP 2024 iss 9 (093B02). The DOI res  
  ↳ fix: Replace the entry with: author={{Particle Data Group} and Navas, S. and others}, title={Review of Particle Physics}, journal={Physical Review D}, volume={110}, pages={030  
  ↳ **verifier:** Same defect, severity critical upheld. Add to the fix's surface list: the rendered reference entry at Papers/gup/index.html:1314 ('doi:10.1093/ptep/ptae127') and the deployed bundle dashboard/src/assets/gup-paper.js (grep -c ptae127 -> 1), which must be rebund
- **gup-L-003** [critical, conf 88, L2] `Papers/gup/refs.bib @misc{cms_alphas_2015}; cited as [CMS 2015] at index.html:377 and described` · **partially** / novel / fix_needs_change  
  cms_alphas_2015: 'Measurement and QCD analysis of double-differential inclusive jet cross sections in pp collisions at sqrt(s)=8 TeV and ratios to 2.76 and 7 TeV', year 2015, note   
  ↳ evidence: Crossref 10.1007/JHEP03(2017)156 -> the 8 TeV double-differential inclusive-jet paper, JHEP 2017(3), published 2017 (arXiv Sept 2016) -- the bib 'year=2015' is wrong for it. The number the paper attri  
  ↳ fix: Split into two entries or replace with the real source: @article{cms_alphas_2015, author={{CMS Collaboration}}, title={Measurement of the inclusive 3-jet production diffe  
  ↳ **verifier:** Downgrade to major, category citation-source-mismatch. Defect as verified: refs.bib cms_alphas_2015 carries year=2015 against a 2017 paper, and cites a different CMS paper than the Lean anchor (AsymptoticFreedomTest.lean:246-248) does for the same 0.0876 +- 0.
- **gup-L-002** [major, conf 92, L2] `index.html:377 (C6), :1017, :1064 ('PDG 2024 reports the world average in the MS-bar scheme as ` · **confirmed** / partially / fix_needs_change  
  the weak mixing angle from PDG 2024 [PDG 2024] (sin^2 theta_W(M_Z) = 0.23121 +- 0.00004 in MS-bar)  
  ↳ evidence: pdftotext of https://pdg.lbl.gov/2024/reviews/rpp2024-rev-standard-model.pdf: Table 10.2 'MS sbZ2 0.23129 +-0.00004'; global-fit table 'all data 0.23129(4)'; text 'the value 0.23129 +- 0.00004 from th  
  ↳ fix: Either (a) relabel to PDG 2020 everywhere in the paper and the quoted code block (matching the Lean anchor as harmonised), or (b) refresh the Lean Measurement to 0.23129   
  ↳ **verifier:** Severity major upheld. Fix must be split by autonomy: option (a) -- relabel the paper prose and the quoted code block to PDG 2020 -- is L2 and is the option that matches HEAD; option (b), refreshing the Lean Measurement to 0.23129, changes a kernel-consumed li
- **gup-L-004** [major, conf 90, L2] `Papers/gup/refs.bib @misc{eriksson_master_map_2026} howpublished={viXra preprint 2602.0117v2}` · **confirmed** / novel / fix_ok  
  Eriksson, Ll., 'Master Map: a 29-test audit for constructive 4D Yang-Mills mass gap', viXra preprint 2602.0117v2, 2026  
  ↳ evidence: WebFetch https://vixra.org/abs/2602.0117 -> 'Advancing U.S. Public Health Surveillance: Leveraging Generative AI ... National HIV Behavioral Surveillance Program', Satyadhar Joshi, 2026-02-21 (v1 only  
  ↳ fix: howpublished={ai.viXra preprint 2602.0117v3, \url{https://ai.vixra.org/abs/2602.0117}}; use the actual title 'THE MASTER MAP -- Audit Experiments Report: Mechanical Audit  
  ↳ **verifier:** Severity major upheld. Extend the fix's surface list: the rendered reference entry Papers/gup/index.html:1298 prints 'viXra preprint 2602.0117v2' and must change with the bib, as must the three deployed bundles (grep -c '2602.0117' -> 1 hit each in dashboard/s
- **gup-L-005** [major, conf 95, L3] `index.html:854 ('Baez & Huerta ... §5.1 Thm. 1'), :863 ('§5.2'), :883 ('Theorem 3 ... the commu` · **confirmed** / novel / fix_ok  
  Baez & Huerta, op. cit., §5.1 Thm. 1: the embedding SU(5) -> Spin(10) lifts ...; §5.2: the Pati-Salam group ... embeds into Spin(10); Theorem 3 (Levi L. Conant Prize 2013): the com  
  ↳ evidence: pdftotext of arXiv:0904.1556: TOC is 1 Introduction (1.1), 2 The Standard Model (2.1-2.5), 3 Grand Unified Theories (3.1 The SU(5) GUT, 3.2 The Spin(10) Theory, 3.3 The Pati-Salam Model, 3.4 The Route  
  ↳ fix: Correct every Baez-Huerta locator: inclSU5_Spin10 -> B-H §3.2 Thm 2; inclPS_Spin10 -> §3.4 (Thms 4-6); baez_huerta_commutative_axiom -> §3.5 Thm 7 ('The cube commutes');   
  ↳ **verifier:** Severity major upheld, evidence upheld with one refinement (Thms 8 and 9 are in Section 4, the Conclusion, not §3.5). EXTEND the fix's site list -- the finder missed five more wrong locators in a second Lean file: PhysProof/Physics/GUT/PatiSalam.lean:98 ('PAPE
- **gup-L-006** [major, conf 85, L3] `index.html:863 ('the Pati-Salam group PS ≅ (Spin(6) x Spin(4))/Z2'), :928 ('The structural-isom` · **confirmed** / novel / fix_ok  
  The structural-isomorphism content of the Pati-Salam result: PS ≅ (Spin(6) x Spin(4))/Z2. A theorem in the physics literature  
  ↳ evidence: Baez-Huerta Theorem 4 (pdftotext line 3234): 'There exists an isomorphism of Lie groups alpha: SU(2) x SU(2) x SU(4) -> Spin(4) x Spin(6)' -- no Z2 quotient. The Z2 appears only for the IMAGE of Spin(  
  ↳ fix: Restate the placeholder's documented content as PS ≅ Spin(4) x Spin(6) (B-H Thm 4) and, separately, that the induced map Spin(4)xSpin(6) -> Spin(10) has kernel Z2 with im  
  ↳ **verifier:** Severity major upheld, confidence raisable to 95 now that PatiSalamGroup is confirmed to be the bare product. Location corrected: the opaque Prop and its docstring are at PhysProof/Physics/GUT/PatiSalam.lean:624-646 (finder said ~614-620). EXTEND the site list
- **gup-L-007** [major, conf 92, L2] `index.html:181 ('PhysLean (Tooby-Smith 2024, [Tooby-Smith 2024]; CPC vol. 308, 2025 ...) alread` · **confirmed** / novel / fix_ok  
  PhysLean ... already formalises ... the Two-Higgs-Doublet potential stability proof (the first physics-paper-error found via formalisation, in Maniatis-von Manteuffel-Nachtmann-Nag  
  ↳ evidence: The 2HDM error is not in the cited 2024 CPC paper: pdftotext of arXiv:2405.08863 has no occurrence of 'Maniatis', 'error' or the 2HDM stability result (its three digitalisation sections are CKM matric  
  ↳ fix: Add @misc{tooby_smith_2026_2hdm, author={Tooby-Smith, J.}, title={Formalizing the stability of the two Higgs doublet model potential into Lean: identifying an error in th  
  ↳ **verifier:** Severity major upheld; the hedge-stripping half is the sharper defect and should be named first (a hedge removed is an over-claim about someone else's priority). Fix as proposed is correct and does not weaken any PhysProof statement. Two additions: (1) the sam
- **gup-L-008** [major, conf 93, L2] `index.html:850 (#1 Spin10 retirement plan: 'the Pin(p,q) group as a subgroup of the Clifford un` · **confirmed** / novel / fix_ok  
  The full construction requires real Clifford algebras Cl(p,q), ... the Pin(p,q) group as a subgroup of the Clifford units, and Spin(p,q) as the even-subalgebra intersection ... Non  
  ↳ evidence: The pinned Mathlib in this repo already has it: .lake/packages/mathlib/Mathlib/LinearAlgebra/CliffordAlgebra/SpinGroup.lean defines `lipschitzGroup` (line 62, a Subgroup of (CliffordAlgebra Q)ˣ), `pin  
  ↳ fix: Rewrite the #1 retirement plan: 'Mathlib already defines pinGroup/spinGroup as submonoids of the Clifford algebra (Mathlib.LinearAlgebra.CliffordAlgebra.SpinGroup); what   
  ↳ **verifier:** Severity major upheld; fix as proposed is correct and is an honest re-costing, not a weakening. Two additions. (1) A second, separable defect sits in the same sentence family: index.html:727 says 'Mathlib v4.30 does not yet support' -- v4.30.0-rc1 is the LEAN 
- **gup-L-009** [major, conf 90, L2] `index.html:408 (§3.2: 'A(16)=0 is a consequence of the triality symmetry of Spin(8) and its gen` · **confirmed** / novel / fix_ok  
  the cubic Casimir of a real or pseudoreal representation vanishes identically [Georgi 1982]  
  ↳ evidence: The 16 of Spin(10) is a COMPLEX representation (its conjugate is the inequivalent 16-bar; that is exactly why one chiral generation fits in it, as the paper itself says at index.html:446 'three genera  
  ↳ fix: Replace both wrong explanations with: 'A(16)=0 because so(10) admits no totally symmetric cubic invariant (d^{abc}=0 for so(N), N != 6), so every representation of Spin(1  
  ↳ **verifier:** Severity major upheld and confidence raisable to 97: the correct explanation is already written in the module the paper is describing (AnomalyCancellation.lean:341-345), so the fix is a re-sync to HEAD, not a new physics judgement. Fix text should be lifted ve
- **gup-L-010** [major, conf 90, L3] `index.html:980 (Blocker #3: 'no non-trivial subgroup of G is contained in U. This is the conclu` · **partially** / partially / fix_needs_change  
  This is the conclusion of the Gleason-Yamabe theorem [Gleason 1952, Yamabe 1953] for locally Euclidean topological groups  
  ↳ evidence: Gleason 1952 ('Groups without small subgroups', Ann. Math. 56(2) 193-212, verified via Crossref 10.2307/1969795) proves the converse direction: a locally compact group with NO small subgroups is a Lie  
  ↳ fix: Rewrite :980: 'NSS is the hypothesis of Gleason's 1952 theorem (NSS locally compact groups are Lie groups); its converse -- every Lie group has NSS -- is elementary and i  
  ↳ **verifier:** Reduce to minor, single defect: index.html:980 states NSS as 'the conclusion of the Gleason-Yamabe theorem' when it is that theorem's hypothesis; :663 and CompactSimple.lean:265-267 already say it correctly. Fix: replace one clause -- 'NSS is the hypothesis of
- **gup-L-011** [major, conf 85, L2] `index.html:797 ('the mass gap bounds the Bekenstein entropy of a verifying region as S <= A/4G ` · **partially** / partially / fix_needs_change  
  the Bekenstein bound in turn limits the computation ... S <= A / 4 G ... named referent Bekenstein 1981  
  ↳ evidence: Bekenstein 1981 (Crossref 10.1103/PhysRevD.23.287, title verified 'Universal upper bound on the entropy-to-energy ratio for bounded systems') states S <= 2 pi k R E /(hbar c): an entropy-to-ENERGY bou  
  ↳ fix: Either cite the holographic bound ('t Hooft 1993 gr-qc/9310026; Susskind 1995 J. Math. Phys. 36 6377; Bousso 1999 JHEP 07 004) for conjunct 4 as stated, or restate conjun  
  ↳ **verifier:** Downgrade major -> minor and narrow to one clause. Surviving defect: index.html:797 calls the S in S <= A/(4G) 'the Bekenstein entropy of a verifying region', which names the entropy-to-energy bound's quantity for the Bekenstein-Hawking area bound's quantity -
- **gup-L-019** [major, conf 90, L2] `index.html:620 ('the antisymmetric two-tensor satisfies A(∧²C^N) = N − 4 [Bilal 2008]') and :62` · **confirmed** / partially / fix_needs_change  
  the three coefficient definitions (anomaly_fundamental, anomaly_antifundamental, anomaly_antisymmetric) ... pin their numerical content against [Bilal 2008, Table 1]  
  ↳ evidence: pdftotext of arXiv:0802.0634 (scratch bilal.txt, 10,773 lines): 'Table 1' (line 5487) is 'All the left-handed particles/antiparticles of one generation in the standard model' -- a table of SM quantum   
  ↳ fix: Cite a source that actually tabulates the cubic anomaly coefficients, e.g. Georgi 1982 (Lie Algebras in Particle Physics, ch. on SU(N) anomalies: A(antisym 2-tensor) = N−  
  ↳ **verifier:** Severity major upheld; scope is WIDER than filed. The bad Bilal locators are also in the Lean, not just the paper: AnomalyCancellation.lean:194 ('Reference: Bilal, Table 1' on anomaly_antisymmetric -- the live instance of exactly this defect), :176 and :208 ('
- **gup-L-022** [major, conf 92, L2] `index.html:377,1017,1064,1113 ([PDG 2024] anchors: sin²θ_W, M_Z, α_s, proton-decay bound); Lean` · **confirmed** / partially / fix_ok  
  the weak mixing angle from PDG 2024 ... sin²θ_W(M_Z) = 0.23121 ± 0.00004 ... M_Z = 91.1876 ± 0.0021 GeV ... PDG 2024 reports  
  ↳ evidence: A new PDG edition has appeared since the predraft date (2026-05-11): Crossref 10.1142/S0217751X26300115 -> 'Review of Particle Physics', Int. J. Mod. Phys. A 41, 2630011, issued 2026-08-05 (Takahashi,  
  ↳ fix: (1) Add @article{pdg_2026, author={{Particle Data Group} and Takahashi, F. and others}, title={Review of Particle Physics}, journal={Int. J. Mod. Phys. A}, volume={41}, p  
  ↳ **verifier:** Severity major upheld; fix correct, with three refinements. (1) The bib entry should use the Crossref-verified form: author={{Particle Data Group} and Takahashi, F. and others}, journal={Int. J. Mod. Phys. A}, volume={41}, number={22}, note={article 2630011}, 
- **gup-L-025** [major, conf 95, L2] `index.html:181 ('GitHub HEPLean/PhysLean; previously HepLean'), §11 external-audit note; refs.b` · **confirmed** / novel / fix_ok  
  PhysLean ... GitHub HEPLean/PhysLean; previously HepLean ... website physlean.com  
  ↳ evidence: curl -sI https://github.com/HEPLean/PhysLean -> 'HTTP/2 301, location: https://github.com/leanprover-community/physlib'. The repository README (raw.githubusercontent.com/leanprover-community/physlib/m  
  ↳ fix: Rename throughout to 'Physlib (formerly PhysLean, formerly HepLean; now under leanprover-community, https://github.com/leanprover-community/physlib, https://physlib.io)'.  
  ↳ **verifier:** Severity major upheld; fix correct. The site list is larger than filed -- the stale name and dead URL appear at index.html:181, :365, :1228 (section heading 'External audit: the PhysLean short-note'), :1232 (GitHub HEPLean/PhysLean, website physlean.com, plus 
- **gup-L-026** [major, conf 93, L2] `index.html:181 ('PhysLean ... already formalises the Standard-Model gauge group, the SU(5) Geor` · **confirmed** / novel / fix_ok  
  PhysLean ... already formalises ... the SU(5) Georgi-Glashow group, the Pati-Salam SU(4) × SU(2) × SU(2) embedding  
  ↳ evidence: Fetched 2026-09-05 from leanprover-community/physlib master: Physlib/Particles/BeyondTheStandardModel/GeorgiGlashow/Basic.lean contains ONLY `informal_definition GaugeGroupI`, `informal_definition inc  
  ↳ fix: Rewrite :181: 'Physlib formalises the Standard-Model gauge group (with its ℤ₆ quotient), local anomaly cancellation as polynomial-equation systems, the 2HDM potential, th  
  ↳ **verifier:** Severity major upheld and the defect is WIDER and partly an UNDER-CLAIM, which the finder did not surface. Beyond index.html:181, the same false premise drives three more passages: :1232 lists Physlib file paths for the SU(5) and Pati-Salam groups as if they w

### riemann__core — 33 findings (4 critical, 16 major, 12 minor, 1 enhancement)

- **riemann-C-001** [critical, conf 97, L2] `Papers/riemann/index.html:453 (§3 step 3), :661 (§6.3); drafts/03-dag.tex:165; drafts/06-stack.` · **confirmed** / novel / fix_ok  
  "Lean anchor: PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean:2626 (spectral_theorem), discharged against the private spectral_theorem_axiom at line 2607. Classifier verd  
  ↳ evidence: grep -rn -E '^(theorem|axiom) +spectral_theorem' PhysProof --include='*.lean' returns ONLY SpectralUniqueness.lean:1810 'theorem spectral_theoremB'. SpectralTheorem.lean:11 header: 'The former open so  
  ↳ fix: Rewrite §3 step 3 and §6.3: anchor = PhysProof/Analysis/SpectralTheory/SpectralUniqueness.lean:1810 spectral_theoremB, statement '∃! E : BorelPVM H, RepresentsBW T hsa E'  
  ↳ **verifier:** CONFIRMED, severity critical is right. Fix is correct and I add: spectral_theoremB is at SpectralUniqueness.lean:1810 (namespace PhysProof.BoundedTransformLift) with statement `(T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) [Nontrivial H] : exists-unique E 
- **riemann-C-002** [critical, conf 96, L2] `Papers/riemann/index.html:125 (header), :133 (abstract), :190, :379 (C2 'the substantive proof ` · **confirmed** / novel / fix_ok  
  "1 sorry-free unconditional companion in Riemann scope (berryKeatingConjecture_unconditional ...) is the substantive proof the paper offers"; step 7: the BerryKeatingOperator struc  
  ↳ evidence: PhysProof/Targets/RiemannHypothesis.lean:279-292 (HONESTY NOTE s711) and :536-548 (CORRECTION s711): 'this statement is NOT equivalent to the Berry-Keating conjecture — the BerryKeatingOperator struct  
  ↳ fix: Re-frame the headline: drop '1 sorry-free unconditional companion' from header/abstract as a substance claim; state that ∃ H, Nonempty (BerryKeatingOperator H) is uncondi  
  ↳ **verifier:** CONFIRMED, critical. Fix is correct and does not weaken any Lean statement (Core Principle 5 respected — it changes only how the paper DESCRIBES the theorem). Autonomy: the finder says L2; the paper-prose half is L2, but the sentence being rewritten is a headl
- **riemann-C-009** [critical, conf 96, L2] `Papers/riemann/index.html:687 (§6.4 'Mathlib's PNT'), :695, :697; refs 'Mathlib Community 2024'` · **confirmed** / novel / fix_ok  
  "Mathlib4 ships the prime number theorem in the Mathlib.NumberTheory.LSeries.PrimeCounting module [Mathlib Community 2024], derived from the Mathlib.NumberTheory.LSeries.Nonvanishi  
  ↳ evidence: ls .lake/packages/mathlib/Mathlib/NumberTheory/LSeries/PrimeCounting.lean → 'No such file or directory' (the LSeries directory listing has no PrimeCounting). Mathlib/NumberTheory/PrimeCounting.lean on  
  ↳ fix: Delete the 'Mathlib's PNT' paragraph and the two follow-ups that rest on it (:687, :695 'Mathlib's PNT prioritises…', :697 'which is what Mathlib follows'); state that Ma  
  ↳ **verifier:** CONFIRMED, critical. Fix is correct. One refinement: the fix should also drop or retarget the two DOWNSTREAM sentences that inherit the false premise — :695 'Mathlib's PNT prioritises a minimal-dependency analytic proof routed through ... Newman's 1980 contour
- **riemann-C-010** [critical, conf 96, L2] `Papers/riemann/index.html:640, :648 (§6.2 'Status … 90%-complete … one named Layer 1 retirement` · **confirmed** / novel / fix_ok  
  "the bounded-measurable extension closes via the principled Layer 1 axiom weighted_stepFun_L2_convergence at line 1858, whose retirement plan (~200 LOC …) names the in-house target  
  ↳ evidence: .refuted-axioms.json: weighted_stepFun_L2_convergence refuted_session 800 ('weighted_stepFun_L2_convergence_refuted (s800, Dirac PVM at theta=1/3 + indicator …)'); integralBounded_indicatorBdd_tendsto  
  ↳ fix: Rewrite §6.2 Status and §6.3 Status-at-HEAD: name the s800/s803 kernel refutations, classify integralBounded (measurable branch) and stones_theorem_forward as warrant-emp  
  ↳ **verifier:** CONFIRMED, critical. Fix is correct and Core-Principle-5-safe (it strengthens the disclosure). Autonomy: the finder says L2; the half that adds 'warrant-empty' and 'inhabitation-only' to §4's bucket taxonomy is a taxonomy change and is L3 (see also C-028's fiv
- **riemann-C-003** [major, conf 95, L2] `Papers/riemann/index.html:509 (step 10 'classifier-verdict-genuine under the s247 discipline'),` · **confirmed** / novel / fix_ok  
  "The first tactic is obtain, not exact some_axiom; the axiom-discharge detector no longer flags the body as direct axiom dispatch. The classifier verdict moves from axiom-discharge  
  ↳ evidence: Live .sorry-db entry: theorem berryKeatingConjecture_unconditional line 524 proof_kind 'axiom_discharged'. RiemannHypothesis.lean:551-560: 'CLASSIFICATION (corrected s797, 2026-08-06 audit Bundle B):   
  ↳ fix: Make §3 step 10, §4 and §11 agree with :539 and with the live classifier: berryKeatingConjecture_unconditional is axiom_discharged (transitively, detect-conclusion-defeq-  
  ↳ **verifier:** CONFIRMED, major. Correct the location to RiemannHypothesis.lean:513-523. Add two paper sites the finder missed: index.html:845 and :868 repeat the same repudiated 'genuine because obtain' argument in §6.8. Fix is correct. Autonomy L3 rather than L2: this is a
- **riemann-C-004** [major, conf 97, L2] `Papers/riemann/index.html:1321 (References, ref-berry_keating_1999a); PhysProof/Targets/Riemann` · **confirmed** / already_handled / fix_ok  
  "Berry, M. V., & Keating, J. P. (1999). H = xp and the Riemann zeros. Nonlinearity, 12(2), 295–301. doi:10.1088/0951-7715/12/2/009"  
  ↳ evidence: META/papers-accuracy-audit-2026-07-26.md RH-01 says 'all 4 Lean docstrings and both paper surfaces fixed'. grep -n Nonlinearity Papers/riemann/index.html → :1321 still prints the Nonlinearity 12(2) 29  
  ↳ fix: Regenerate index.html from refs.bib (or hand-edit :1321) to the @incollection form; replace 'Nonlinearity 12 (1999)' with 'in Supersymmetry and Trace Formulae: Chaos and   
  ↳ **verifier:** CONFIRMED, major, and I would RAISE it: META/papers-accuracy-audit-2026-07-26.md RH-01 states 'all 4 Lean docstrings and both paper surfaces fixed', which is false for index.html:1321 and for the journal name in the Lean. Marked already_handled because RH-01 f
- **riemann-C-005** [major, conf 99, L1] `Papers/riemann/index.html:174,184,190,379,383,437,439,445,461,472,477,485,487,493,503,509,517,5` · **confirmed** / already_handled / fix_ok  
  e.g. "berry_keating_operator_existence_axiom, declared inline at PhysProof/Targets/RiemannHypothesis.lean:365 and registered ... at PhysProof/Axioms/MathLibDebt.lean:424"; "berryKe  
  ↳ evidence: grep -n -E '^(theorem|def|axiom|structure) ' PhysProof/Targets/RiemannHypothesis.lean: NontrivialZetaZero 185 (paper 144), BerryKeatingOperator 233 (171), berryKeatingConjecture 293 (209), def BerryKe  
  ↳ fix: Either print the pinned commit hash (build.sh already records git rev-parse HEAD per :220) next to every line anchor, or drop line numbers in favour of declaration names   
  ↳ **verifier:** CONFIRMED, major. This is RH-02 from META/papers-accuracy-audit-2026-07-26.md ('systematic Lean line-reference drift, +6 to +251 lines') — already_handled as a FILED finding whose recommended structural fix (cite declaration names plus a pinned SHA) was never 
- **riemann-C-006** [major, conf 98, L1] `Papers/riemann/index.html:472, :477 (§3 step 6), :714, :732 (§6.5); refs.bib:301 (loeffler_stol` · **confirmed** / novel / fix_ok  
  "live at Mathlib.NumberTheory.LSeries.{HurwitzZeta,RiemannZeta,ZetaEquiv,Nonvanishing,Convergence}"  
  ↳ evidence: ls .lake/packages/mathlib/Mathlib/NumberTheory/LSeries/ → HurwitzZeta.lean, HurwitzZetaEven/Odd/Values, RiemannZeta.lean, Nonvanishing.lean, Convergence.lean, ZetaZeros.lean … but no ZetaEquiv.lean; `  
  ↳ fix: Replace ZetaEquiv with the real modules (RiemannZeta for riemannZeta_one_sub; ZetaZeros for isDiscrete_riemannZetaZeros; Nonvanishing for riemannZeta_ne_zero_of_one_le_re  
  ↳ **verifier:** CONFIRMED, major. Fix is correct (riemannZeta_one_sub lives in RiemannZeta.lean; riemannZeta_ne_zero_of_one_le_re is at Nonvanishing.lean:410 — I verified that line). Autonomy L1 is right for the module-name substitution. Surfaces: Papers/riemann/index.html + 
- **riemann-C-007** [major, conf 95, L2] `Papers/riemann/index.html:178, :383, :400, :401, :501 ('BLOCKED (3 blockers)', 'gap ... current` · **confirmed** / novel / fix_needs_change  
  "the audit returns BLOCKED (3 blockers) — the three named blockers being residue_theorem, riemann_zeta_specialization, and berry_keating_spectral_bridge"  
  ↳ evidence: python3 scripts/release-audit.py --pillar riemann (run 2026-09-05): 'Verdict: BLOCKED (2 blocker(s))' — residue_theorem (drafted, not filed) and berry_keating_spectral_bridge; riemann_zeta_specializat  
  ↳ fix: Paper: update to the live verdict and name the resolved blocker as resolved (under-claim). Project (outside paper, L2): update docs/pillar-criteria.json referent_theorems  
  ↳ **verifier:** CONFIRMED, major. The PAPER half of the fix is correct and is an under-claim correction (the paper reports more blockage than exists). The PROJECT half needs a change: editing docs/pillar-criteria.json referent_theorems would flip the public pillar verdict fro
- **riemann-C-011** [major, conf 93, L2] `Papers/riemann/index.html:640, :644 (§6.2)` · **confirmed** / novel / fix_ok  
  "define ∫^(n) f dE as a step function …, verify that the sequence is Cauchy in the operator norm topology …, and take the limit"; "Mathlib's C*-algebra continuous functional calcul  
  ↳ evidence: PVMIntegration.lean:3827-3832: integralBounded is built as `InnerProductSpace.continuousLinearMapOfBilin (sesquilinearFormOfBounded E f hf_bdd hconv)` from `stepApprox_convergence` — a sesquilinear-fo  
  ↳ fix: Replace the two paragraphs with the actual construction (weak/sesquilinear definition via stepApprox_convergence → continuousLinearMapOfBilin; no CFC dependency) and drop  
  ↳ **verifier:** CONFIRMED, major. Fix is correct. Add one point: the file also ships `integralBoundedContinuous` (PVMIntegration.lean:3858) as the axiom-free continuous-f route with `integralBoundedContinuous_eq_integralBounded` tying them — that is the honest thing to name w
- **riemann-C-012** [major, conf 92, L2] `Papers/riemann/index.html:461 (§3 step 4: 'axiom-discharged (the unconditional companion)') vs ` · **confirmed** / novel / fix_ok  
  "Classifier verdict: specified (conditional form) / axiom-discharged (the unconditional companion)" vs "The first tactic is by_cases, so the classifier records proof_kind = genuine  
  ↳ evidence: .sorry-db: stones_theorem_unconditional (StonesTheorem.lean:3359) proof_kind 'genuine'; body (StonesTheorem.lean:3359-3372) is `by_cases hSub : Subsingleton H · exact stones_theorem_unconditional_of_s  
  ↳ fix: Make §3 and §6.3 agree; describe stones_theorem_unconditional as 'classifier genuine (case split), mathematically axiom-discharged on every Nontrivial H' and flag the cla  
  ↳ **verifier:** CONFIRMED, major. Fix is correct and importantly does NOT propose changing the Lean or the classifier output — it proposes describing both honestly, which is the right call. Autonomy: paper half L2; the parenthetical suggestion to extend detect-conclusion-defe
- **riemann-C-013** [major, conf 93, L2] `Papers/riemann/index.html:431 ('spectrum_real … the one fact Step 10 cannot proceed without'), ` · **confirmed** / novel / fix_ok  
  "proves the load-bearing fact σ(T) ⊂ ℝ … (the spectrum_real theorem, the one fact Step 10 cannot proceed without)"; "The spectral bridge is the formal content of the Hilbert-Polya   
  ↳ evidence: grep -n spectrum_real PhysProof/Targets/RiemannHypothesis.lean → only docstring lines 843, 851 and a #check at 974; no proof uses it. spectralBridge (:861) takes `(_bk : BerryKeatingOperator H)` UNUSE  
  ↳ fix: State plainly that spectralBridge/riemannHypothesis_conditional carry no spectral content (hrec ⟺ conclusion; _bk unused) and that spectrum_real is not a dependency of St  
  ↳ **verifier:** CONFIRMED, major. Fix is correct and does not weaken anything. One caution against over-correction: the finder's phrasing 'spectrum_real is not a dependency of Step 10' is right for the PROOF but the paper's §6.8 also uses spectrum_real to explain the INTENDED
- **riemann-C-015** [major, conf 97, L2] `Papers/riemann/index.html:563 (§5 'The static figure is pinned to a single commit'), :585` · **confirmed** / novel / fix_ok  
  "The build script for the paper (Papers/riemann/build.sh) records the git rev-parse HEAD at PDF-compile time and embeds it as a metadata stamp in the SVG."; "the paper cites a spec  
  ↳ evidence: cat Papers/riemann/build.sh: 47 lines, no `git`, no `rev-parse`, no SVG handling (grep -n rev-parse → nothing); it only dispatches to `make paper` or opens index.html. grep -o -E '\b[0-9a-f]{7,40}\b'   
  ↳ fix: Either implement the stamp (build.sh: `git rev-parse HEAD` → SVG <metadata> and a printed hash in the header/§10) or delete the two sentences and print the hash the numbe  
  ↳ **verifier:** CONFIRMED, major. Fix is correct; the 'either implement or delete' framing is right and the delete branch is the honest minimum. This is the load-bearing dependency of C-005: every stale line number is defensible ONLY if a hash is printed, so C-005 and C-015 m
- **riemann-C-017** [major, conf 97, L2] `Papers/riemann/index.html:763 (§6.6), echoed :891, :866` · **confirmed** / novel / fix_ok  
  "the critical-line decomposition is the conjunct stronger than RH proper …: it asserts not merely Re(z) = 1/2 (which would follow from zerosAreEigenvalues alone, given a more refin  
  ↳ evidence: For any z ∈ ℂ, z = 1/2 + i·Im(z) ⟺ Re(z) = 1/2 (compare real parts; imaginary parts agree identically). Lean confirms the equivalence is one `simp` step each way: zero_re_eq_half (RiemannHypothesis.le  
  ↳ fix: Replace with: 'the decomposition clause is equivalent to Re(z)=1/2, i.e. it IS the Riemann Hypothesis; the axiom therefore asserts RH conjoined with bare operator existen  
  ↳ **verifier:** CONFIRMED, major. This is the finding with the cleanest kernel evidence in the unit. Fix is correct and is a strengthening, not a weakening. Autonomy: L2 as filed is defensible for paper prose, but the replacement sentence asserts a mathematical equivalence ab
- **riemann-C-018** [major, conf 95, L2] `Papers/riemann/index.html:835-842 (§6.8 'The headline theorem. The conditional RH capstone'), :` · **confirmed** / novel / fix_ok  
  "The conditional RH capstone at RiemannHypothesis.lean:427: theorem berryKeatingConjecture_unconditional : ∃ (H : Type) …, Nonempty (BerryKeatingOperator H)" followed by "The four-  
  ↳ evidence: The formal statement printed at :837-842 has conclusion `Nonempty (BerryKeatingOperator H)` and no hypothesis; it says nothing about the real part of any zero. The informal gloss at :866 describes rie  
  ↳ fix: Print riemannHypothesis_conditional as the 'conditional RH' theorem (and say its hypothesis hrec is RH restated, per riemann-C-013); describe berryKeatingConjecture_uncon  
  ↳ **verifier:** CONFIRMED, major. Fix is correct on all three points ('precisely' -> 'contains' is the right minimal repair). Cross-reference: the repair must be consistent with C-002 (the bare-existence statement is axiom-free provable) and C-013 (the conditional theorem's h
- **riemann-C-021** [major, conf 85, L2] `Papers/riemann/index.html:170, :886, :933, :972, :1374 (ref wightman_1959 'Earliest written rec` · **confirmed** / already_handled / fix_needs_change  
  "Hilbert and Pólya's oral conjecture of 1914 … (reported retrospectively in Wightman 1959 [Wightman 1959] and standardised by Edwards 1974)"; "Wightman, A. S. (1959) … Earliest wri  
  ↳ evidence: Odlyzko's documentary page on the conjecture (fetched https://www-users.cse.umn.edu/~odlyzko/polya/index.html): Pólya 'never published this remark' and 'there appears to be no published mention of it   
  ↳ fix: Cite Pólya's 1982 letter to Odlyzko (reproduced on Odlyzko's page) for the origin and Montgomery 1973 as the earliest published mention; drop the Wightman 1959 and Edward  
  ↳ **verifier:** CONFIRMED, major. already_handled: META/papers-accuracy-audit-2026-07-26.md lists RH-04 ('Hilbert-Polya "1914" has no publication behind it') as an unrepaired pre-publication item, so this is a filed-but-unfixed finding, now with the primary source attached. f
- **riemann-C-022** [major, conf 97, L1] `Papers/riemann/index.html:1012 (§9 density)` · **confirmed** / novel / fix_ok  
  "N(10^13) ≈ 1.97 × 10^13 (Gourdon), in agreement with the von Mangoldt prediction"  
  ↳ evidence: python3: N(T) = T/(2π)·log(T/(2π)) − T/(2π) + 7/8 at T = 1e13 gives 4.3124e13, not 1.97e13 (off by a factor 2.19). Gourdon's computation is of the first 10^13 ZEROS, whose height is T ≈ 2.446e12 (the   
  ↳ fix: Either 'N(2.446 × 10^12) = 10^13' or 'N(10^13) ≈ 4.31 × 10^13'; state which and recompute.  
  ↳ **verifier:** CONFIRMED, major. Fix is correct; of the two options offered, 'N(2.446 x 10^12) = 10^13' is the one that matches what Gourdon actually computed and keeps :1012 consistent with :992. Autonomy L1 correct. Surfaces: Papers/riemann/index.html + the DEPLOYED parity
- **riemann-C-023** [major, conf 94, L2] `Papers/riemann/index.html:1006 ('the MontgomeryPairCorrelationHolds.placeholder carrier is empi` · **confirmed** / novel / fix_ok  
  "the MontgomeryPairCorrelationHolds.placeholder carrier is empirically anchored against Odlyzko's numerical work via the Validation/ scaffold described above."  
  ↳ evidence: ls PhysProof/Validation | grep -i -E 'riemann|zeta' → nothing; grep -rli 'montgomery|odlyzko' PhysProof/Validation → no Riemann-specific file (hits are unrelated). RiemannHypothesis.lean:919-925: the   
  ↳ fix: Delete the :1006 sentence or rewrite as 'would be anchored once Validation/RiemannNumericalZerosTest.lean lands'; rewrite C5 to say the Riemann pillar currently contribut  
  ↳ **verifier:** CONFIRMED, major. Fix is correct and is the honest direction (it removes an empirical-coupling claim the tree does not support). Note for whoever lands it: the honest §9 already says the right thing twice (:994, :1016) — the repair is to delete the one sentenc
- **riemann-C-025** [major, conf 93, L2] `Papers/riemann/index.html:1314 ('David Loeffler and Greg Stoll, whose 2025 Mathlib contribution` · **confirmed** / novel / fix_ok  
  "the analytic foundation laid by David Loeffler and Greg Stoll, whose 2025 Mathlib contribution formalised the Hurwitz zeta function …"  
  ↳ evidence: git -C .lake/packages/mathlib log --diff-filter=A: HurwitzZeta.lean 2024-05-27 David Loeffler (#12897); RiemannZeta.lean (Riemann zeta as special case of Hurwitz) 2024-05-31 David Loeffler (#13273); N  
  ↳ fix: Cite Loeffler (2024, Mathlib #12897/#13273) for Hurwitz/Riemann zeta and Stoll, M. (2024, #19043) for nonvanishing; fix both name forms; verify or drop the arXiv:2501.043  
  ↳ **verifier:** CONFIRMED, major. Fix is correct. Naming a real person incorrectly twice in a live paper is the sharpest half — treat the given-name repair as the priority. Surfaces: Papers/riemann/index.html + the DEPLOYED parity copy dashboard/src/assets/riemann-paper.js (s
- **riemann-C-033** [major, conf 97, L2] `PhysProof/Targets/RiemannHypothesis.lean:20 (dashboard `links:` block: 'Loeffler & Stoll, Forma` · **confirmed** / novel / fix_ok  
  "Loeffler & Stoll, Formalizing the Riemann zeta function (2025) | https://arxiv.org/abs/2501.04348"  
  ↳ evidence: WebFetch https://arxiv.org/abs/2501.04348 → title 'Integral moment of the Riemann zeta function and Hecke L functions', sole author Zhaoyan Chen, an analytic-number-theory moments paper with no Lean/M  
  ↳ fix: Remove the arXiv link or replace it with the Mathlib PRs (#12897, #13273, #19043) / mathlib4_docs pages; regenerate the dashboard node links.  
  ↳ **verifier:** CONFIRMED, major. Fix is correct: remove the link or point at the real PRs, which I verified — #12897 (Loeffler, 2024-05-27, HurwitzZeta), #13273 (Loeffler, 2024-05-31, RiemannZeta), #19043 (Michael Stoll, 2024-11-18, Nonvanishing). Autonomy L2 correct (a docs

### riemann__literature — 29 findings (3 critical, 9 major, 13 minor, 4 enhancement)

- **riemann-L-01** [critical, conf 88, L2] `Papers/riemann/refs.bib (wightman_1959 note); drafts/01-introduction.tex:21-23; drafts/07-gaps.` · **confirmed** / partially / fix_ok  
  refs.bib: 'Earliest written record of the Hilbert--Pólya conjecture; transcribed from oral tradition.' Text: 'Hilbert and Pólya's oral conjecture of 1914 ... reported retrospective  
  ↳ evidence: Wightman 1959 (Lille CNRS colloquium, 'Quelques problèmes mathématiques de la théorie quantique relativiste') is a QFT-axioms lecture; no source ties it to Hilbert–Pólya. The custodian of the conjectu  
  ↳ fix: Replace every 'reported in Wightman 1959 / standardised by Edwards 1974' with: 'suggested orally by Pólya to Landau c. 1912–14 (Pólya, letter to Odlyzko, 3 Jan 1982); ear  
  ↳ **verifier:** Sites: refs.bib:170 (note), drafts/01-introduction.tex:21-23, drafts/07-gaps.tex:93-95, drafts/08-bk-axiom.tex:26-28, index.html:170, 886, 933, 972, 1374. Fix as proposed, PLUS: (1) add index.html:886; (2) autonomy level is L2 (content change to a non-gated pr
- **riemann-L-13** [critical, conf 97, L1] `Papers/riemann/refs.bib (newman_1980, doi field); index.html reference list entry ref-newman_19` · **confirmed** / novel / fix_needs_change  
  newman_1980: 'Simple analytic proof of the prime number theorem', Amer. Math. Monthly 87(9) 693–696, doi 10.1080/00029890.1980.11995128  
  ↳ evidence: Crossref (fetched https://api.crossref.org/works/10.1080/00029890.1980.11995128) resolves to E. R. Swart, 'The Philosophical Implications of the Four-Color Problem', AMM 87(9) 697–707 (1980) — a diffe  
  ↳ fix: Set doi = {10.2307/2321853} (JSTOR) for newman_1980; regenerate index.html reference list.  
  ↳ **verifier:** Severity critical confirmed. FIX CHANGE: set doi = {10.1080/00029890.1980.11995126}, NOT the finder's 10.2307/2321853 -- the former is Crossref-verified against title, author and pages; the latter has no Crossref record I could retrieve. Two sites: refs.bib:80
- **riemann-L-14** [critical, conf 97, L1] `Papers/riemann/refs.bib (hellinger_toeplitz_1910, doi field); index.html ref-hellinger_toeplitz` · **confirmed** / novel / fix_ok  
  hellinger_toeplitz_1910: Math. Ann. 69, 289–330, doi 10.1007/BF01456825  
  ↳ evidence: Crossref (fetched https://api.crossref.org/works/10.1007/BF01456825) resolves to Paul Funk, 'Beiträge zur Theorie der Kugelfunktionen', Math. Ann. 77(1) 136–152 (1915). Crossref bibliographic query re  
  ↳ fix: doi = {10.1007/BF01456325}.  
  ↳ **verifier:** Fix exactly as proposed: doi = {10.1007/BF01456325}. Severity critical confirmed. Two sites: refs.bib:344 and index.html:1336. Autonomy L2. Confined to Papers/riemann (grep for BF01456825 across Papers/ hits only these two).
- **riemann-L-02** [major, conf 95, L2] `drafts/09-empirical.tex:228-230; index.html:1012` · **confirmed** / novel / fix_needs_change  
  '$N(10^{13}) \approx 1.97 \times 10^{13}$ (Gourdon 2004), in agreement with the von Mangoldt prediction'  
  ↳ evidence: python3: N(T)=T/2π·log(T/2π)−T/2π+7/8 at T=1e13 gives 4.3124e13, not 1.97e13. Gourdon 2004 did not compute zeros up to height 10^13: his 10^13 zeros lie below height ≈2.446e12 (N(2.446e12)=1.0000e13 b  
  ↳ fix: Replace with a statement Gourdon actually supports, e.g. 'the 10^13-th zero lies at height ≈2.4462×10^12, where N(T) agrees with the Riemann–von Mangoldt formula (Gourdon  
  ↳ **verifier:** Add drafts/11-limits.tex:82-83 and index.html:1203 to the site list. FIX CHANGE: do not print 'the 10^13-th zero lies at height ~2.4462x10^12' as if quoting Gourdon -- I searched his paper and he does not state it; 2.446x10^12 is a value I derived from Riemann
- **riemann-L-03** [major, conf 90, L2] `drafts/08-bk-axiom.tex:59-61, 167-169; drafts/06-stack.tex:622-623, 706-707; index.html:738, 93` · **confirmed** / novel / fix_ok  
  Sierra and Townsend 2008: 'the Hamiltonian H=(xp+px)/2 with modified boundary conditions'; 'refined the regulator to a smooth quantum-mechanical confining potential'; 'discusses th  
  ↳ evidence: arXiv:0805.4079 abstract (fetched): 'we show how the absorption spectrum model of Connes emerges as the lowest Landau level limit of a specific quantum mechanical model for a charged particle on a pla  
  ↳ fix: Describe Sierra–Townsend 2008 as 'a Landau-level realisation of Connes's absorption-spectrum regularisation of xp'. If the 'smooth confining potential / compact xp' varia  
  ↳ **verifier:** Fix as proposed. Two additions. (1) Autonomy L2 (verified: no Lean docstring cites Sierra-Townsend). (2) 06-stack.tex:704-707 / index.html:956 attribute path (a) 'with Sierra-Townsend smoothing' TO the in-house retirement plan registered in MathLibDebt.lean. I
- **riemann-L-04** [major, conf 88, L2] `drafts/08-bk-axiom.tex:61-63; drafts/06-stack.tex:623-626; index.html:738, 937` · **confirmed** / novel / fix_ok  
  Bender–Brody–Müller 2017: 'a PT-symmetric variant on a complex contour'; 'pursued a PT-symmetric non-Hermitian variant with similarly suggestive spectral statistics'.  
  ↳ evidence: arXiv:1608.03679 / PRL 118, 130201 abstract (fetched): 'if the eigenfunctions obey a suitable boundary condition, then the associated eigenvalues correspond to the nontrivial zeros ... While Ĥ is not   
  ↳ fix: Rewrite: 'Bender, Brody and Müller 2017 proposed a non-Hermitian operator with classical limit 2xp whose formal eigenvalues, under a boundary condition, are the zeros; iĤ  
  ↳ **verifier:** Severity: major -> minor. Fix text as proposed; autonomy L2. Note the direction of the error for the record: the paper UNDER-states what Bender-Brody-Muller claim ('suggestive statistics' for an asserted exact correspondence) while OVER-stating the setting ('c
- **riemann-L-05** [major, conf 93, L2] `drafts/09-empirical.tex:56-58, 99-102; drafts/02-contributions.tex:143-145; drafts/11-limits.te` · **confirmed** / novel / fix_ok  
  'rigorous interval-arithmetic verification on the first 10^{11} in Platt 2010'; 'The modern numerical horizon, supplemented by rigorous interval arithmetic in Platt's 2010 work for  
  ↳ evidence: Platt & Trudgian, 'The Riemann hypothesis is true up to 3·10^12', Bull. LMS 53 (2021), doi:10.1112/blms.12460, arXiv:2004.09765 (fetched): 'We verify numerically, in a rigorous way using interval arit  
  ↳ fix: Add platt_trudgian_2021 to refs.bib; rewrite the horizon sentence: 'rigorously verified to height 3·10^12 (≈1.2×10^13 zeros) by Platt & Trudgian 2021, superseding both Go  
  ↳ **verifier:** Fix as proposed; autonomy L2. Interacts with L-18 (the platt_2010 entry's year is also wrong) -- apply both in one edit: platt_trudgian_2021 added as the operative rigorous bound, platt_2011 retained as the earlier thesis. One precision the fix should keep: Pl
- **riemann-L-09** [major, conf 92, L2] `Papers/riemann/refs.bib (mathlib_cauchy_integral note); drafts/10.5-mathlib-campaign.tex:36, 14` · **confirmed** / novel / fix_needs_change  
  'Cauchy's integral formula ... merged ≈ April 2024 (PR #10000)'; 'Cauchy's integral formula has been present since approximately April 2024'  
  ↳ evidence: mathlib3 PR #10000 (fetched https://github.com/leanprover-community/mathlib3/pull/10000): 'feat(measure_theory/integral): Cauchy integral formula for a circle', author urkud, merged 5 January 2022. Th  
  ↳ fix: 'Cauchy's integral formula has been in Mathlib since January 2022 (mathlib3 PR #10000, Y. Kudryashov; ported to Mathlib 4 in 2023)'. Fix bib note and both text sites.  
  ↳ **verifier:** Fix substance correct, one clause unverified: I could not date the Mathlib-4 port, so do NOT print 'ported to Mathlib 4 in 2023' as a fact. Use: 'Cauchy's integral formula has been in Mathlib since January 2022 (mathlib3 PR #10000, Y. Kudryashov; the Lean 4 fi
- **riemann-L-15** [major, conf 93, L2] `drafts/06-stack.tex:406-416, 426, 456-461, 497-499; index.html:687, 695` · **confirmed** / novel / fix_ok  
  'Mathlib4 ships the prime number theorem in the Mathlib.NumberTheory.LSeries.PrimeCounting module, derived from ... Nonvanishing ... upstreamed in 2024 as part of the Loeffler–Stol  
  ↳ evidence: Pinned Mathlib is v4.30.0-rc1 (lake-manifest.json, rev 0c154d67, 2026-04-04) — the very version the paper names. `ls .lake/packages/mathlib/Mathlib/NumberTheory/LSeries/` contains no PrimeCounting.lea  
  ↳ fix: Rewrite the paragraph: Mathlib (v4.30) has Chebyshev bounds, ζ(1+it)≠0 (Nonvanishing) and Dirichlet's theorem, but NOT the asymptotic π(x)∼x/log x; the PNT is proved in t  
  ↳ **verifier:** Fix as proposed; autonomy L2. Sites confirmed: drafts/06-stack.tex:405-416, 419-428, 456-461, 490-499; index.html:687, 695. TWO ADDITIONS. (1) refs.bib:301 (the loeffler_stoll_2025 note) also ends '...and the Newman-style PNT chain' -- same false claim, must b
- **riemann-L-16** [major, conf 92, L2] `drafts/11-limits.tex:90-93; index.html:1205` · **confirmed** / novel / fix_ok  
  'Bombieri's 2000 statement of the Clay problem reviews the analytic state of the art and notes the physics-inspired Berry–Keating proposal as one of several open directions.'  
  ↳ evidence: Fetched the official description (https://www.claymath.org/wp-content/uploads/2022/05/riemann.pdf, 'Problems of the Millennium: The Riemann Hypothesis', E. Bombieri); pdftotext + grep -i 'berry|keatin  
  ↳ fix: 'Bombieri's 2000 statement reviews the analytic state of the art and records the Hilbert–Pólya view and the Montgomery–Odlyzko–Rudnick–Sarnak random-matrix evidence; the   
  ↳ **verifier:** Fix as proposed; autonomy L2. Useful interaction to record in the same edit: this same paragraph of Bombieri IS a citable in-bibliography source for the Hilbert-Polya view, which is what L-01 needs as a replacement for the fabricated Wightman attribution. Fixi
- **riemann-L-24** [major, conf 90, L2] `drafts/11-limits.tex:75-85 ('The fraction of nontrivial zeros known to lie exactly on the criti` · **confirmed** / novel / fix_needs_change  
  Best unconditional proportion on the critical line is 2/5 (Conrey 1989); Lean's analytic-number-theory frontier is Mathlib + PNT+ + strongpnt.  
  ↳ evidence: Alpöge & Furman, 'More than two thirds of the zeta zeros are simple and on the critical line', arXiv:2608.13637 (v1 2026-08-13, v2 2026-08-19; fetched): 'at least two thirds of the nontrivial zeros ..  
  ↳ fix: Revise §11: 'Levinson 1/3 (1974), Conrey 2/5 (1989), 5/12 (Pratt et al. 2020), 2/3 simple-and-on-the-line (Alpöge–Furman 2026, Lean-verified)'; add both refs; in §6/§10.5  
  ↳ **verifier:** Severity major confirmed for the sec.11 half. FOUR fix changes. (1) Alpoge-Furman is a three-week-old unrefereed arXiv preprint. The paper must label it as such and must not present 2/3 as settled literature; the honest form is 'announced unconditionally in th
- **riemann-L-28** [major, conf 95, L2] `index.html:453, 661; drafts/03-dag.tex:165; drafts/06-stack.tex:306` · **confirmed** / novel / fix_needs_change  
  'spectral_theorem at SpectralTheorem.lean:2626, discharged against the private spectral_theorem_axiom at line 2607. Classifier verdict: axiom-discharged'; 'closes via the principle  
  ↳ evidence: `grep -rn 'theorem spectral_theorem\b\|spectral_theorem_axiom' PhysProof` finds only docstrings/tombstones: both declarations were DELETED in s797 (MathLibDebt.lean:1039-1042 comment; SpectralTheorem.  
  ↳ fix: Re-anchor the spectral-theorem node to `spectral_theoremB` (SpectralUniqueness.lean:1810), verdict genuine, standard axioms only; note the grade change (RepresentsBW over  
  ↳ **verifier:** Fix substance right; three changes. (1) AUTONOMY IS L3, not blank: this changes a published classifier verdict (axiom-discharged -> genuine) and a Figure-1 node colour, both governed by the honest-count framework. (2) THE REPLACEMENT MUST CARRY THE GRADE CAVEA

### signed-riesz__core — 19 findings (8 major, 11 minor)

- **signed-riesz-C-001** [major, conf 98, L1] `Papers/theorem-shorts/signed-riesz/index.html lines 100,137,142 (+ draft.tex:52,114; main.tex:1` · **confirmed** / novel / fix_ok  
  'Lean anchor: PhysProof/Analysis/Measure/SignedRiesz.lean:1207 · closed session 419, iter-24, commit 624d9eac' and §2 'The Lean declaration as it lives in the repository at the clo  
  ↳ evidence: git show 624d9eac6:PhysProof/Analysis/Measure/SignedRiesz.lean | grep -n '^theorem signed_riesz_representation$' → 1177 (file is 1289 lines). Today: grep -n '^theorem signed_riesz_representation$' → 1  
  ↳ fix: Cite by declaration name + pinned commit permalink (e.g. sourcehut blob at 624d9eac6 → line 1177), or drop line numbers entirely and keep only `signed_riesz_representatio  
  ↳ **verifier:** Locations correct. Add two things the fix should name: (a) the deployed bundle dashboard/src/assets/signed-riesz-paper.js is a fifth surface (auto-generated by scripts/bundle-signed-riesz-paper.js; header says 'Bundled from source mtime: 2026-07-26T20:16:53Z' 
- **signed-riesz-C-002** [major, conf 97, L1] `index.html lines 164,172,187,197,208,258,354 — SignedRiesz.lean:82-83, :1132, :159, :1007, :101` · **confirmed** / novel / fix_ok  
  Every secondary line reference is presented as 'as it lives ... at the closing commit 624d9eac'  
  ↳ evidence: At 624d9eac6 (git show): variable block 81-82, signed_riesz_representation_exists 1131, bddPosPart 158, signedRieszPosMeasure 1006, signedRieszNegMeasure 1012, signedRieszMeasure 1037, signed_riesz_no  
  ↳ fix: Regenerate every line reference from one declared snapshot (recommend the actual drafting HEAD 7bcd7e581 and say so, or re-pin everything to 624d9eac6 and delete the asse  
  ↳ **verifier:** Confirmed as written. One refinement to the fix: the honest pin is 7bcd7e581 (s421, 2026-05-07) for every secondary number AND for the assert_no_sorry guard, but 624d9eac6 for the closing of the theorem itself -- the paper is describing two different events wi
- **signed-riesz-C-003** [major, conf 95, L2] `index.html line 100 (dateline+scope), 142, 354, 391 — 'guarded by an assert_no_sorry linter' at` · **confirmed** / novel / fix_needs_change  
  The theorem is closed sorry-free ... and guarded by an assert_no_sorry linter (at the closing commit 624d9eac)  
  ↳ evidence: git show 624d9eac6:PhysProof/Analysis/Measure/SignedRiesz.lean | grep -n assert_no_sorry → (empty). The two guards (signed_riesz_nonzero_measure, signed_riesz_representation) were added in 7bcd7e581 (  
  ↳ fix: (a) Attribute the guard to s421 / 7bcd7e581. (b) Rewrite §6: assert_no_sorry guards sorry-freedom; the trio-only axiom set is verified by #print axioms / .axiom-closure-c  
  ↳ **verifier:** Two changes. (1) Half (a) is the same root cause as C-002 (all secondary refs pinned to 7bcd7e581) -- fold it into C-002's single renumber rather than fixing it twice. The distinctive, load-bearing content of this finding is (b) alone. (2) Autonomy is mis-set:
- **signed-riesz-C-004** [major, conf 99, L1] `index.html line 111 (abstract) and line 134 (§1): 'MeasureTheory.RealRMK.rieszMeasure'` · **confirmed** / novel / fix_ok  
  Mathlib version 4.30 carries the positive case as MeasureTheory.RealRMK.rieszMeasure in Mathlib.MeasureTheory.Integral.RieszMarkovKakutani.Real  
  ↳ evidence: Lean probe `#check @MeasureTheory.RealRMK.rieszMeasure` → 'Unknown identifier'; `#check @MeasureTheory.RealRMK.integral_rieszMeasure` → 'Unknown identifier'. .lake/packages/mathlib/Mathlib/MeasureTheo  
  ↳ fix: Replace `MeasureTheory.RealRMK.rieszMeasure` with `RealRMK.rieszMeasure` in the abstract and §1 (and draft.tex/main.tex).  
  ↳ **verifier:** Confirmed. Surfaces to touch (grep-verified): index.html x4 (abstract line 108, Sec.1 line 134, Sec.3 line 197, Sec.5 line 317), dashboard/src/assets/signed-riesz-paper.js x4, draft.tex:34,255,613, main.tex:138. The unqualified `RealRMK.rieszMeasure` already u
- **signed-riesz-C-005** [major, conf 96, L1] `index.html line 411 (References: rudin_1991) and every 'Rudin 1991 §6 / §6.19' cite (lines 132,` · **confirmed** / partially / fix_needs_change  
  Rudin, W. (1991). Functional Analysis (2nd ed.). McGraw-Hill. ISBN 0-07-054236-8. §6 develops signed measures and the Riesz–Markov–Kakutani theorem; §6.19 carries the uniqueness ar  
  ↳ evidence: META/papers-accuracy-audit-2026-07-26.md §signed-riesz records this as FIXED ('metadata and note described two different books'). refs.bib:80-88 was changed to 'Real and Complex Analysis' but the serv  
  ↳ fix: In index.html + bundle: 'Rudin, W. (1987). Real and Complex Analysis (3rd ed.). McGraw-Hill. ISBN 0-07-054234-1.' and change the cite key/label to Rudin 1987 (or keep key  
  ↳ **verifier:** Fix is right as far as it goes; it must be extended by one item the finder missed. The SAME s738 commit introduced a NEW bibliographic error in the same file: `git show 499d01728 -- .../refs.bib` shows `-edition = {2nd}` / `+edition = {3rd}` applied to folland
- **signed-riesz-C-006** [major, conf 95, L1] `index.html <title> line 6 ('18-session'); §1 line 145 ('18 iterations across 14 calendar sessio` · **confirmed** / partially / fix_needs_change  
  eighteen iterations across fourteen calendar sessions (PhysProof sessions 408–419)  
  ↳ evidence: python3 -c 'print(419-408+1)' → 12; the abstract (line 111) already says 'twelve calendar sessions', so the paper contradicts itself. The prior audit (07-26) reports this FIXED; only the abstract was   
  ↳ fix: Replace all 'fourteen/14' with 'twelve/12' (408–419 inclusive, verified by JOURNAL/session-408..419.md each mentioning SignedRiesz), fix <title> to 'eighteen-iteration',   
  ↳ **verifier:** Fix direction correct; its justification is wrong and must be replaced. 'verified by JOURNAL/session-408..419.md each mentioning SignedRiesz' does NOT hold: grep -c SignedRiesz gives 408:5 409:5 410:3 411:3 412:3 413:2 414:1 415:1 416:0 417:0 418:1 419:10 -- s
- **signed-riesz-C-008** [major, conf 96, L2] `index.html line 282 (§4 iter-10 'ContinuousMap.posPart and ContinuousMap.negPart') and line 325` · **confirmed** / novel / fix_needs_change  
  Upstream consumed: Mathlib's ContinuousMap.posPart, ContinuousMap.negPart  
  ↳ evidence: grep -rn 'def posPart' .lake/packages/mathlib/Mathlib → only AEEqFun, Lp, SimpleFunc versions; grep posPart in Mathlib/Topology/ContinuousMap/ → only BoundedContinuousFunction lemmas (Bounded/Normed.l  
  ↳ fix: §4 iter-10: 'in-house `posPart`/`negPart` on C(K, ℝ) (`SignedRiesz.lean:493,497`), built on Mathlib's `Lattice C(K, ℝ)` from `Topology.ContinuousMap.Ordered`'. §5: move p  
  ↳ **verifier:** Confirmed, but the fix over-reaches on one clause. Mathlib DOES have Mathlib/Topology/ContinuousMap/Lattice.lean, so the paper's separate references to `Topology.ContinuousMap.Lattice` (Sec.4 iter-9, Sec.5 catch-all) are legitimate and must be kept -- only `Co
- **signed-riesz-C-009** [major, conf 90, L2] `index.html lines 175 (§2 'Pseudo-metrizability is the standard textbook precondition for the un` · **confirmed** / novel / fix_needs_change  
  The hypothesis is the textbook hypothesis ... Folland [§7.3] uses metrizability ... There is no level of abstraction at which the proof typechecks while a sharper version remains o  
  ↳ evidence: Folland, Real Analysis 2nd ed., Thm 7.17 (§7.3, 'The dual of C_0(X)'): X locally compact Hausdorff, I ∈ C_0(X)*, ∃! μ ∈ M(X) = regular complex Borel measures — no metrizability anywhere in §7.3; Rudin  
  ↳ fix: Rewrite §2/§6: 'Textbooks obtain uniqueness by restricting to regular measures on any compact Hausdorff K; we instead assume pseudo-metrizability, under which every finit  
  ↳ **verifier:** Severity major and the Sec.2/Sec.6 rewrite are right. Three changes to the fix. (1) The proposed companion `signed_riesz_representation_regular` is a new Lean statement = L3; file it as a proposal, do not execute it during an audit, and do not let the prose pr

### signed-riesz__literature — 13 findings (5 major, 6 minor, 2 enhancement)

- **signed-riesz-L-001** [major, conf 97, L1] `Papers/theorem-shorts/signed-riesz/refs.bib entry rudin_1991 (edition/year/ISBN fields)` · **confirmed** / partially / fix_ok  
  @book{rudin_1991, title={Real and Complex Analysis}, edition={2nd}, publisher={McGraw-Hill}, year={1987}, isbn={0-07-054234-1}}  
  ↳ evidence: OpenLibrary ISBN 0070542341 -> {'title':'Real and complex analysis','edition_name':'3rd ed.','publish_date':'1987'} (curl https://openlibrary.org/isbn/0070542341.json). The 1987 McGraw-Hill printing w  
  ↳ fix: In refs.bib set rudin_1991 edition={3rd}; keep year 1987 / ISBN 0-07-054234-1; optionally rename key to rudin_1987 (4 cite sites in draft.tex) since the key year no longe  
  ↳ **verifier:** Unchanged in substance; two refinements to the fix. (1) Prefer NOT renaming the key: rudin_1991 -> rudin_1987 would touch 4 \cite sites in draft.tex plus 4 '#ref-rudin_1991' anchors, 4 'Rudin 1991' visible labels and 1 id in index.html and the same 4+1 in dash
- **signed-riesz-L-002** [major, conf 98, L1] `Papers/theorem-shorts/signed-riesz/refs.bib entry folland_1999 (edition field)` · **confirmed** / novel / fix_ok  
  @book{folland_1999, title={Real Analysis: Modern Techniques and Their Applications}, edition={3rd}, publisher={Wiley-Interscience}, year={1999}, isbn={0-471-31716-0}}  
  ↳ evidence: OpenLibrary ISBN 0471317160 -> {'title':'Real analysis','subtitle':'modern techniques and their applications','edition_name':'2nd ed.','publish_date':'1999','publishers':['Wiley']}. No third edition o  
  ↳ fix: refs.bib folland_1999: edition={2nd}.  
  ↳ **verifier:** Confirmed as written. Severity 'major' is defensible but I would call it moderate-major: the defect is confined to refs.bib and the PDF is not built/served (Papers/README.md:47 records the short as 'not currently auto-regenerated'), so no published surface cur
- **signed-riesz-L-003** [major, conf 96, L2] `Papers/theorem-shorts/signed-riesz/index.html References block (Rudin entry) and dashboard/src/` · **confirmed** / partially / fix_needs_change  
  Rudin, W. (1991). Functional Analysis (2nd ed.). McGraw-Hill. ISBN 0-07-054236-8. §6 develops signed measures and the Riesz–Markov–Kakutani theorem; §6.19 carries the uniqueness ar  
  ↳ evidence: grep -o 'Rudin, W. ([0-9]*). [^.]*\.[^.]*\.' dashboard/src/assets/signed-riesz-paper.js -> 'Rudin, W. (1991). <em>Functional Analysis</em> (2nd ed.).'; python count of 'Real and Complex Analysis' in i  
  ↳ fix: Regenerate index.html's reference list from refs.bib (after L-001/L-002) or hand-edit the Rudin entry to 'Rudin, W. (1987). Real and Complex Analysis (3rd ed.). McGraw-Hi  
  ↳ **verifier:** Confirmed; the fix is incomplete on one point. Beyond the References entry, index.html carries 4 '#ref-rudin_1991' cite anchors whose visible label reads 'Rudin 1991' (4 occurrences) at lines 132/175/343/353-ish, and the bundle carries the same 4 - if the entr
- **signed-riesz-L-010** [major, conf 95, L2] `Papers/theorem-shorts/signed-riesz/draft.tex §1 ('Cybenko's \S III proof routes through signed ` · **confirmed** / novel / fix_ok  
  Cybenko's §III proof routes through signed Riesz ... using a discriminatory-function lemma [Cybenko 1989] Lemma 1 to force the measure to be zero  
  ↳ evidence: pdftotext of Cybenko 1989 (MCSS 2(4):303-314, copy fetched from cognitivemedium.com/magic_paper/assets/Cybenko.pdf): section headings are arabic '1. Introduction', '2. Main Results', '3. Application t  
  ↳ fix: Write 'Cybenko's Theorem 1 (§2) routes through signed Riesz ... then Lemma 1 (§2) forces μ = 0' and correct the bib note to 'Theorem 1 (§2) invokes Hahn–Banach + the (sig  
  ↳ **verifier:** Confirmed as written. Two refinements. (1) Partial defence worth recording so the correction is not itself an over-correction: '§III' read as §3 is not baseless, since §3's Theorem 2 is proved by combining Theorem 1 (which does use Riesz) with Lemma 1 - the de
- **signed-riesz-L-011** [major, conf 88, L2] `Papers/theorem-shorts/signed-riesz/draft.tex §5 'Downstream unblocked' item 2 ('The ReLU discri` · **confirmed** / novel / fix_needs_change  
  The ReLU discriminatory property: ∫ relu(w·x+b) dμ = 0 for all w,b implies μ = 0. Cybenko 1989 Lemma 1, direct because ReLU is non-zero on a half-space.  
  ↳ evidence: Cybenko 1989 Lemma 1 (pdftotext, p. 307) reads verbatim 'Any bounded, measurable sigmoidal function, σ, is discriminatory. In particular, any continuous sigmoidal function is discriminatory.' ReLU is   
  ↳ fix: Say 'the ReLU analogue of Cybenko's Lemma 1 (Cybenko proves it for bounded sigmoidals; ReLU is covered by Leshno–Lin–Pinkus–Schocken 1993, Theorem 1)' and add \cite{leshn  
  ↳ **verifier:** Confirmed, but the proposed replacement wording would introduce a second misattribution and must be changed. Leshno-Lin-Pinkus-Schocken 1993 proves the UAT for locally-bounded non-polynomial activations (hence ReLU); it does NOT prove 'ReLU is discriminatory' 

### modules-and-ledgers__core — 29 findings (13 major, 16 minor)

- **ML-001** [major, conf 90, L1] `.papers-render-audit.json (generated 2026-08-31T02:46:20Z); consumed by scripts/papers-coverage` · **partially** / novel / fix_needs_change  
  summary: pass 236 / fail 4 / render_fail 4 — files flagged katex_errors: PhysProof/Algebra/LieGroup/CompactSimple.lean (3× \begin{psmallmatrix}), SOConnectivity.lean (1× psmallmatr  
  ↳ evidence: All four defects are already fixed on disk by commits 98f1f7ed2 (s894, 2026-08-30) and dd78f62ce (s895, 2026-08-31): `grep -l psmallmatrix Papers/modules/*.html | wc -l` → 0; `grep -c '\\end{}' Papers  
  ↳ fix: Re-run `make papers-render-check` (node tests/papers-render-audit.js) after the s895 pages are deployed to KV, commit the refreshed .papers-render-audit.json, and have pa  
  ↳ **verifier:** Two defects, not one. (1) STALE REPORT (minor, L1): .papers-render-audit.json's four katex_errors rows are pre-fix artifacts of a run that straddled commit 98f1f7ed2; papers-coverage-audit.py merges them with no staleness guard. (2) NEW, and the reason the fir
- **ML-002** [major, conf 97, L1] `.papers-db entries for PhysProof/Validation/CosmologyGravity/BlackHoleShadowTest.lean and PhysP` · **confirmed** / partially / fix_needs_change  
  Papers/README.md: module pages 'are auto-generated from the source tree by scripts/export-papers-html.py' and 'regenerated on each session end'. The DB paper for BlackHoleShadowTes  
  ↳ evidence: In-memory re-export of all 235 .papers-db entries through export-papers-html.py TEMPLATE+normalize_katex and byte-diff against Papers/modules/ → exactly 2 files differ (BlackHoleShadowTest: 2 lines, `  
  ↳ fix: Patch the two .papers-db `paper` strings to the corrected text (or force-regenerate exactly those two nodes) so DB == disk, then add an exporter self-check (`--check` mod  
  ↳ **verifier:** Same defect, one degree worse than stated. The finding frames the risk as prospective ('a plain re-export would silently re-publish a wrong constant band'). It is not prospective: scripts/deploy-dashboard.sh:625-655 pushes .papers-db's raw `paper` text to prod
- **ML-003** [major, conf 95, L2] `Papers/modules/PhysProof_Physics_QFT_Constructive_RenormalizationGroup.html (published module p` · **confirmed** / novel / fix_needs_change  
  "The two registered theorems in the file — asymptotic_freedom_SUN and uv_stability — are both proved without sorry, giving a closed formal foundation for the RG flow used downstrea  
  ↳ evidence: `grep -n uv_stability PhysProof/Physics/QFT/Constructive/RenormalizationGroup.lean` → line 79 `* uv_stability — Balaban's UV stability result (sorry'd)`; line 403 `theorem uv_stability (N : ℕ) (_hN :   
  ↳ fix: Regenerate the RenormalizationGroup node (`make papers` will do so: input_hash no longer matches) and re-export; until then add a stale banner. Longer-term: export-papers  
  ↳ **verifier:** Claim and evidence stand as written. Two corrections to the fix. (1) The flag is `--file PATH`, not a bare `make papers`: `python3 scripts/generate-papers.py --file PhysProof/Physics/QFT/Constructive/RenormalizationGroup.lean` (scripts/generate-papers.py:13,32
- **ML-004** [major, conf 95, L2] `Papers/modules/PhysProof_Foundations_QuantumDarwinism_SpectrumBroadcast.html` · **confirmed** / novel / fix_ok  
  "In PhysProof the theorem strong_qd_implies_approx_sbs proves, sorry-free, the existence of a positive constant C with C ≤ √ε + √δ — establishing that the error functional is well-  
  ↳ evidence: Current Lean (PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcast.lean:489,513): `opaque StrongQDImpliesApproxSBS : Prop` and `axiom strong_qd_implies_approx_sbs : StrongQDImpliesApproxSBS`; docs  
  ↳ fix: Regenerate the SpectrumBroadcast node and re-export; and add to export-papers-html.py a cheap cross-check that flags any page sentence pairing 'theorem/proves/sorry-free'  
  ↳ **verifier:** Stands as written; severity major is right, arguably the worst of the set since the page's sentence is not merely stale but describes a retired honesty defect as a result. One addition to the fix: the proposed ~30-line lint (flag any page sentence pairing 'the
- **ML-006** [major, conf 97, L2] `README.md:152-163 (root README, '## Published papers')` · **confirmed** / partially / fix_ok  
  "Six papers are published and served from the dashboard (… header → "Interesting Papers")" followed by a 6-row table (awareness, in-verse, validation-as-proof, chiang-reply, cyclic  
  ↳ evidence: Papers/README.md status ledger marks 13 rows LIVE (+ einselection, absent from that ledger but LIVE per Papers/einselection-coarse-grained/README.md and dashboard/src/index.js:550). dashboard/src/html  
  ↳ fix: Replace the hand-written table with the 13/14-row list (or generate it from scripts/paper-manifests.py's PAPERS registry + the pillar/short routes) and change 'Six' to th  
  ↳ **verifier:** Stands. Two additions. (1) The same undercount appears on two more surfaces that must move in one pass: docs/PITCHES.md:112 ('seven published papers', ML-008) and CLAUDE.md:188 ('The eleven companion papers', ML-009) -- three hand-maintained lists, three diffe
- **ML-007** [major, conf 95, L3] `README.md:136` · **confirmed** / partially / fix_needs_change  
  "The paper introduces a four-condition property AWARENESS (small caps, technical sense, strictly weaker than phenomenal consciousness)"  
  ↳ evidence: CLAUDE.md Project Identity: 'paper V4.0 retired the earlier "strictly weaker" phrasing; only non-entailment was ever proved'; docs/STRATEGY.md:201-204 says the same; Papers/awareness/index.html is at   
  ↳ fix: Rewrite to the V4.0+ wording used in CLAUDE.md/STRATEGY.md: 'entailing no phenomenal property and claiming no rank on a consciousness scale'.  
  ↳ **verifier:** Claim confirmed; the LOCATION is incomplete and the fix inherits the gap. `grep -rn 'strictly weaker'` over the repo shows the retired phrasing survives at TWO places in README.md, not one: line 5 (the opening paragraph, the first sentence a GitHub visitor rea
- **ML-011** [major, conf 98, L2] `Papers/README.md (Standalone list + Status ledger table)` · **confirmed** / partially / fix_ok  
  "the table at the bottom of this section is the authoritative ledger" — 16 rows, none for einselection-coarse-grained.  
  ↳ evidence: Papers/einselection-coarse-grained/README.md: 'Status: V1.0 · 2026-08-21 · LIVE'; dashboard/src/index.js:549-551 serves /einselection-coarse-grained; dashboard bundle dashboard/src/assets/einselection  
  ↳ fix: Add the standalone bullet and the ledger row: einselection-coarse-grained | V1.0 | 2026-08-21 | Foundations/QuantumDarwinism/{Einselection,Redundancy,ObjectivityBound,Bro  
  ↳ **verifier:** Stands, and the fix's last clause ('also update the s738 footnote') is more load-bearing than it reads -- that footnote is itself wrong in two more places, and an executor should sweep all three at once. The footnote after the ledger says 'awareness -> V4.0' w
- **ML-018** [major, conf 97, L2] `dashboard/src/html/client-app.js:6104-6122 (Interesting Papers dropdown data)` · **confirmed** / novel / fix_ok  
  date cells: awareness 'April 2026 · V4.0'; in-verse 'April 2026 · V1.3'; chiang-reply 'June 2026 · V1.3'; cyclic-universe 'June 2026 · V2'; compression-intelligence 'June 2026 · V1  
  ↳ evidence: Served index.html banners (and the bundles, verified to contain them): awareness V4.1 (2026-07-26), in-verse V1.4, chiang-reply V1.4, cyclic-universe V2.1, compression-intelligence V2.1, aware-sun V4.  
  ↳ fix: Correct the eight cells (or derive label/date from a single registry — scripts/paper-manifests.py already knows every slug; add version+date there and emit into client-ap  
  ↳ **verifier:** Confirmed with one counting correction and one addition. COUNTING: PP_PAPERS at client-app.js:6104-6122 holds 12 entries, not 13; the thirteenth date cell ('May 2026 · V1' for yang-mills) is in PP_PILLARS at ~6130, so the fix must edit two arrays in that file,
- **ML-019** [major, conf 95, L2] `dashboard/src/lib/site-registry.js:57-101` · **confirmed** / novel / fix_needs_change  
  date: 'April 2026 · V4.0' (awareness), 'April 2026 · V1.3' (in-verse), 'June 2026 · V1.3' (chiang-reply), 'June 2026 · V1.0' (compression-intelligence), 'July 2026 · V4.0' (aware-s  
  ↳ evidence: Same stale cells as ML-018 duplicated in a second hand-maintained registry (served pages are V4.1 / V1.4 / V1.4 / V2.1 / V4.1 / V1.1 respectively). Two registries with the same eight-cell drift show t  
  ↳ fix: Fix alongside ML-018 from one source; add a cross-surface lint (`make lint-surfaces` family) that greps each served index.html banner and compares to both registries.  
  ↳ **verifier:** Confirmed but UNDERCOUNTED: site-registry.js carries EIGHT stale cells, not six. The finder's own evidence line lists six served versions and silently drops two entries that are also wrong: line ~73 cyclic-universe `date: 'June 2026 · V2'` against a served 'Ve
- **ML-023** [major, conf 97, L2] `Papers/modules/PhysProof_Foundations_InformationThermodynamics_ThermoTriangle.html` · **confirmed** / novel / fix_needs_change  
  "…falls strictly below the bound — the \"sub-Landauer\" regime in which the bound is approached but not saturated (landauer_berut_sub_saturation, proved by norm_num after unfolding  
  ↳ evidence: `grep -c landauer_berut_sub_saturation PhysProof/Foundations/InformationThermodynamics/ThermoTriangle.lean` → 0 (2 hits at generation commit b0fef32c3). The declaration was replaced in s647/s648 (comm  
  ↳ fix: Regenerate the ThermoTriangle node now (do not wait for a full `make papers`): `python3 scripts/generate-papers.py --only PhysProof/Foundations/InformationThermodynamics/  
  ↳ **verifier:** Claim and evidence stand; the fix's mechanics are wrong in one detail and incomplete in another. (1) scripts/generate-papers.py has no `--only` flag; the single-file flag is `--file PATH` (usage block at line 13, parsed at 327-330). The command is `python3 scr
- **ML-024** [major, conf 97, L2] `Papers/modules/PhysProof_Validation_LandauerTest.html` · **confirmed** / novel / fix_needs_change  
  "(landauer_long_chain_jun_brackets_limit_berut_undersaturates) The Jun 1σ band brackets the Landauer limit while the Bérut 1σ band lies entirely below it." and "Bérut's … undersatu  
  ↳ evidence: `grep -c landauer_long_chain_jun_brackets_limit_berut_undersaturates PhysProof/Validation/LandauerTest.lean` → 0 (2 at b0fef32c3). Current theorem (line 357) `landauer_long_chain_jun_and_berut_bracket  
  ↳ fix: Regenerate the LandauerTest node and re-export (same mechanism as ML-023).  
  ↳ **verifier:** Stands. Same two mechanical corrections as ML-023: the flag is `--file PATH` not `--only`, and re-export must be followed by `make deploy` because production KV is fed from .papers-db rather than from Papers/modules/. Worth pairing in one commit with ML-023 --
- **ML-025** [major, conf 97, L2] `Papers/modules/PhysProof_Validation_CrossValidation.html` · **confirmed** / novel / fix_needs_change  
  "The theorem glueball_spectrum_resolved conjoins glueball_0pp_2pp_disjoint and glueball_2pp_0mp_disjoint." … "(iv) the glueball states 0++, 2++, 0−+ are pairwise disjoint" (single   
  ↳ evidence: `grep -c glueball_2pp_0mp_disjoint PhysProof/Validation/CrossValidation.lean` → 0 (1 at b0fef32c3). Current `glueball_spectrum_resolved` (line ~304) concludes `glueball_0pp.disjointFrom glueball_2pp ∧  
  ↳ fix: Regenerate the CrossValidation node and re-export; add the 'page predates source' banner mechanism.  
  ↳ **verifier:** Confirmed, and there is a SECOND defect at the same place that the finding misses and that the proposed fix would silently reproduce. PhysProof/Validation/CrossValidation.lean:32 -- the module's own '## Main results' docstring, under the heading '### Agreement
- **ML-029** [major, conf 90, L2] `Papers/modules/*.html (235 pages) vs PhysProof/**/*.lean at HEAD` · **partially** / novel / fix_ok  
  Papers/README.md: the pages 'provide citation-stable URLs for each formalized object' and are 'auto-generated from the source tree'.  
  ↳ evidence: Reproducible drift measurement (python, read-only): (a) cache criterion — generate-papers.py compute_input_hash recomputed for all 235 entries against HEAD + .sorry-db/.references-db/.narratives-db: 0  
  ↳ fix: (1) Regenerate the 7+4 named nodes immediately (targeted, not the $150 full run). (2) Make staleness visible: exporter stamps each page with generated_at + source blob ha  
  ↳ **verifier:** Headline numbers survive with the buckets re-sorted. Cache-stale 235/235 and source-changed 235/235: CONFIRMED exactly. Statement-level drift: 8 pages assert something retired or false (the finder's 7 plus BornRuleFromBits, moved out of the citation bucket), 1


## Source

### U00__audit — 12 findings (1 major, 6 minor, 5 enhancement)

- **U00__audit-001** [major, conf 95, L2] `PhysProof/Linter.lean:263-286 (checkBarePropField) / :308 (barePropField)` · **confirmed** / novel / fix_ok  
  The build-gated `barePropField` linter has been unable to fire on ANY structure field since the session-253 'tightening' (commit be37adc58). It whnf's the field PROJECTION's full t  
  ↳ evidence: Probe scratchpad/agents/U00/probe1.lean (import PhysProof.Linter; `structure PCBareProp where p : Prop`; `#lint only vacuousDecl sorryInDef barePropField`): output lists 13 errors from sorryInDef+vacu  
  ↳ fix: Replace the raw-type check with: `let some (.inductInfo ind) := env.find? declName | return none` then `forallBoundedTelescope fieldInfo.type (some (ind.numParams + 1)) f  
  ↳ **verifier:** Confirmed as stated. Three additions the finder did not make. (a) Cross-link: prop-2026-08-19-004 (OPEN, s853) argues `make lint` may be declared advisory because 'the REAL gate here is the Lean build itself (6 build-gated linters block compilation)' -- that p

### U01__audit — 29 findings (3 major, 19 minor, 7 enhancement)

- **U01__audit-001** [major, conf 95, L2] `PhysProof/Algebra/LieGroup/MatrixLieGroup.lean:1330 SpecialUnitaryGroup.killingForm_negative_de` · **confirmed** / novel / fix_ok  
  .sorry-db labels the MatrixLieGroup theorem `killingForm_negative_definite` proof_kind=axiom_discharged, but the proof is a genuine pure-kernel argument (posSemidef trace) with no   
  ↳ evidence: (1) .axiom-closure-census.json 'impure' has NO entry for PhysProof.SpecialUnitaryGroup.killingForm_negative_definite (only PhysProof.CompactSimpleLieGroup.killingForm_negative_definite, axioms=[Killin  
  ↳ fix: Key the classifier's axiom_discharged/specified/vacuous sets by (file, name) or by fully-qualified name (the report already carries `file`); re-run `make honesty`; the Ma  
  ↳ **verifier:** Same defect, one numeric correction: relabelling this record does NOT move the headline. Headline done = genuine + specified + axiom_discharged, so the record stays inside it; what changes is the split (+1 genuine, -1 axiom-discharged) i.e. the dashboard's 'ho
- **U01__audit-005** [major, conf 95, L3] `PhysProof/Algebra/LieGroup/Representations.lean:293 LieGroupRep.IsIrreducible` · **confirmed** / novel / fix_ok  
  The nontriviality guard `V ≠ PUnit →` is a type-level inequality that does not exclude zero-dimensional representation spaces: the zero representation on `Fin 0 → ℂ` satisfies IsIr  
  ↳ evidence: Probe (agents/U01/probe2.lean, compiled clean): `example : (LieGroupRep.trivial (SpecialUnitaryGroup 2) (Fin 0 → ℂ)).IsIrreducible := by intro _ W _; exact Or.inl Submodule.eq_bot_of_subsingleton` and  
  ↳ fix: L3 statement change: `def IsIrreducible ρ : Prop := Nontrivial V ∧ ∀ W : Submodule ℂ V, (∀ g, ∀ w ∈ W, ρ.ρ g w ∈ W) → W = ⊥ ∨ W = ⊤`. Adjust `schurs_lemma` (replace the `  
  ↳ **verifier:** One caveat to flag when executing: strengthening the predicate to `Nontrivial V AND (forall W ...)` makes every theorem that TAKES `hrho : IsIrreducible` formally weaker (schurs_lemma, schurs_lemma_endo, intertwiner_eq_zero_of_inequiv, highest_weight_classific
- **U01__audit-006** [major, conf 92, L3] `PhysProof/Algebra/LieGroup/CompactSimple.lean:873 lieDim (and :850 compact_simple_classificatio` · **confirmed** / partially / fix_ok  
  `lieDim G` is kernel-provably the SAME natural number for every compact simple group: `lieDim SU(2) = lieDim SU(3) = lieDim E₈ = lieDim G₂` all close by `rfl`. `yangMillsFieldConte  
  ↳ evidence: Probe (agents/U01/probe2.lean): `example : @lieDim (SpecialUnitaryGroup 2) _ _ (instCompactSimpleLieGroupSU 2 (by norm_num)) = lieDim E₈ := rfl` and `example : lieDim G₂ = lieDim E₈ := rfl` compile. `  
  ↳ fix: L3. Minimal honest step (~150 LOC): add a field `lieDim : ℕ` (or `lieAlgDim`) to `CompactSimpleLieGroup` — or a separate class `HasLieDim G` — with instances SU(n) ↦ n²−1  
  ↳ **verifier:** Severity is right as 'major' only in the sense of consequence, not of concealment: the s647 docstring is a complete and honest admission, so the defect is 'disclosed but unmarked in the kernel'. The most valuable and cheapest part of the proposed fix is the re

### U02__audit — 13 findings (2 major, 5 minor, 6 enhancement)

- **U02__audit-001** [major, conf 95, L3] `PhysProof/Algebra/LieGroup/SpecialOrthogonalGroup.lean:2151 SpecialOrthogonalGroup.SU2_double_c` · **confirmed** / already_handled / fix_needs_change  
  Six live, sorry-free, pure-kernel theorems of this file — including the headline SU(2)→SO(3) double cover — are classified proof_kind='stale', provenance='vanished' in .sorry-db an  
  ↳ evidence: python3 over .sorry-db: all six records → file=…/MatrixLieGroup.lean, status=done, proof_kind=stale, provenance=vanished (lines 1698/1719/2038/2518/3257/3404, none of which exist in MatrixLieGroup.lea  
  ↳ fix: Re-point the six records' file/line to SpecialOrthogonalGroup.lean (the guard block at :2255 is 'auto-generated from .sorry-db' and already names them) and rerun the prov  
  ↳ **verifier:** Seven (not six) .sorry-db done-records still point at the pre-split path PhysProof/Algebra/LieGroup/MatrixLieGroup.lean - adjointMatrix_orthogonal, adjointMatrix_det, ker_subset_pair, surj_of_trace_pos, SU2_to_SO3_surjective, SU2_double_covers_SO3, liealgebra_
- **U02__audit-002** [major, conf 90, L3] `PhysProof/Targets/ConstructiveProofChain.lean:443-457 bakryEmeryStep (narrates PhysProof.bakryE` · **confirmed** / partially / fix_needs_change  
  bakryEmeryStep records status := .proved, modulePath 'Algebra.LieGroup.MatrixLieGroup', keyResult 'bakryEmeryCurvature_SUN', output 'Ric(SU(N)) = N/4, LSI seed', physicsContent 'Po  
  ↳ evidence: grep -n bakryEmeryCurvature_SUN PhysProof/Algebra/LieGroup/MatrixLieGroup.lean → none; PhysProof/Algebra/LieGroup/SpecialOrthogonalGroup.lean:2178-2196 honesty note ('none of the analytic chain … is f  
  ↳ fix: modulePath := "Algebra.LieGroup.SpecialOrthogonalGroup"; status := .partiallyDone (or a new 'definition-only' tag), output/physicsContent reworded to 'literature constant  
  ↳ **verifier:** Same defect, three surfaces not two: ConstructiveProofChain.lean:444-457 (modulePath -> Algebra.LieGroup.SpecialOrthogonalGroup; status .proved -> .partiallyDone; output/physicsContent reworded to 'literature constant N/4 recorded; Ricci tensor and LSI not for

### U03__audit — 22 findings (1 critical, 3 major, 14 minor, 4 enhancement)

- **U03__audit-005** [critical, conf 99, L3] `PhysProof/Analysis/Distribution/OperatorValuedDistribution.lean:259 adjointFieldMap_exists_axio` · **confirmed** / novel / fix_ok  
  The axiom is FALSE, not merely 'not provable' as its docstring says: it quantifies over EVERY `OperatorValuedDistribution n H`, and the structure admits instances whose functional   
  ↳ evidence: Probe /tmp/claude-1000/-home-mischa-projects-PhysProof/acb3d66c-5778-40c3-8a24-b89d8a33e7d2/scratchpad/agents/U03/ovd_refute.lean — counter-model: H₀ = ℓ²(ℕ,ℂ), D = span of the standard Hilbert basis   
  ↳ fix: L3 (statement change on a published type), the fix the docstring itself names: add a structure field `adjoint_vector_exists : ∀ f y, ∃ z : H, ∀ x : commonDomain, ⟪x, z⟫ =  
  ↳ **verifier:** Add one surface the finding and the proposal both under-state and one it over-states. UNDER: .axiom-stratification.json:573 files this axiom at level 3 'Physics Standard' with reason 'Physics standard: Wightman axiom: adjoint field existence' -- a KERNEL-REFUT
- **U03__audit-006** [major, conf 95, L1] `PhysProof/Analysis/Distribution/OperatorValuedDistribution.lean:236-258 (axiom docstring), :10 ` · **confirmed** / novel / fix_ok  
  The docstring calls the axiom 'NOT provable from the current structure' and 'the Riesz-representation boundedness debt ... not yet available'; the NARRATIVE says the debt is a 'Rie  
  ↳ evidence: sed -n 236-258p; sed -n 146-153p; probe in finding 005.  
  ↳ fix: L1 docstring: replace 'NOT provable' with 'REFUTED (kernel-checked counter-model, <file>)'; retire the 'upstream boundedness infrastructure' reason (the fix is structural  
  ↳ **verifier:** Add: the same NARRATIVE paragraph (:146-149) also says 'Of five declarations, four are fully proved including the complete adjoint OVD and its double-adjoint domain invariance' -- under the refutation those four are warrant-empty, not 'fully proved', so that s
- **U03__audit-009** [major, conf 88, L3] `PhysProof/Analysis/FunctionalIntegral/GaussianMeasure.lean:617-620 CameronMartinSpace; :826 cam` · **confirmed** / novel / fix_ok  
  `CameronMartinSpace μ := Set.range μ.covariance` is NOT the Cameron-Martin space. The docstring itself says 'H_CM = Range(C^{1/2})' and two lines later 'h ∈ H_CM iff ∃ k, C k = h'   
  ↳ evidence: sed -n 605-620p (docstring says Range(C^{1/2}) then defines Range C); sed -n 826-830p (theorem quantifies over `hh : h ∈ CameronMartinSpace μ`). Bogachev, Gaussian Measures, Thm 2.4.5 / Cor 2.4.3: H(γ  
  ↳ fix: L3 (published name/statement): either (a) rename `CameronMartinSpace` → `covarianceRange` and retitle `cameron_martin` → `cameron_martin_of_mem_range_covariance`, keeping  
  ↳ **verifier:** Prefer option (a) and drop option (b) as written. (b) would break `covariance_mem_cameronMartinSpace` (:622), `zero_mem_` (:630) and `add_mem_` (:638), all of which are proved by exhibiting a C-preimage, and the square root it proposes to use is not available:
- **U03__audit-014** [major, conf 95, L2] `PhysProof/Analysis/FunctionalIntegral/ReflectionPositivity.lean:386-396 OSHilbertSpace` · **confirmed** / novel / fix_needs_change  
  `OSHilbertSpace rp` is a `def … : Type` and NO instance (InnerProductSpace, CompleteSpace, NormedAddCommGroup, even AddCommGroup) is declared or derivable for it by typeclass searc  
  ↳ evidence: Probe agents/U03/rp_probe.lean: `#synth InnerProductSpace ℝ (OSHilbertSpace rp)` → 'failed to synthesize SeminormedAddCommGroup (OSHilbertSpace rp)'; `#synth CompleteSpace` → 'failed to synthesize Uni  
  ↳ fix: L2 (~40 LOC): declare `instance (rp) : NormedAddCommGroup (OSHilbertSpace rp)`, `InnerProductSpace ℝ (OSHilbertSpace rp)`, `CompleteSpace (OSHilbertSpace rp)` by unfoldin  
  ↳ **verifier:** Two additions the fix must carry. (1) The identical blindness exists one layer up: Reconstruction.lean:525 `def OS_HilbertSpace (os : OSTheory) : Type := ReflPos.OSHilbertSpace os.toReflectionPositive` is a second opaque wrapper, so instances declared on OSHil

### U04__audit — 11 findings (1 major, 5 minor, 5 enhancement)

- **U04__audit-001** [major, conf 97, L1] `PhysProof/Analysis/Hermitian/CourantFischerMinMax.lean:1490-1522 courant_fischer_min_max; :1090` · **confirmed** / novel / fix_ok  
  The file's headline exports only `Module.End.HasEigenvalue T (courantFischerValue T k)` — that the min-max value is SOME eigenvalue — while the actual Courant–Fischer theorem (the   
  ↳ evidence: grep -n 'have hCF' PhysProof/Analysis/Hermitian/CourantFischerMinMax.lean -> 1467 (identity proved locally, consumed only by rw). grep -n 'theorem courant_fischer_min_max ' -> conclusion is HasEigenva  
  ↳ fix: Add (L1, no existing statement touched) `courantFischerValue_le_eigenvalue`, `eigenvalue_le_courantFischerValue`, and `courantFischerValue_eq_eigenvalue` at index k with   
  ↳ **verifier:** [minor/moderate, under-claim] PhysProof/Analysis/Hermitian/CourantFischerMinMax.lean: the Courant-Fischer IDENTITY is proved but never named. `courant_fischer_min_max` (:1516) exports only `HasEigenvalue T (courantFischerValue T k : C)`; the identity `courantF

### U05__audit — 15 findings (9 minor, 6 enhancement)


### U06__audit — 14 findings (1 major, 9 minor, 4 enhancement)

- **U06__audit-001** [major, conf 88, L3] `PhysProof/Analysis/SpectralGap/CorrelationDecay.lean:985-1247 exponential_decay_implies_spectra` · **confirmed** / novel / fix_ok  
  Since s771 (commit 172c7e103: `SpectralMeasure` gained the `represents : PVMRepresentsC T pvm` field, tying `E.pvm` to `Ham` via the clamp calculus) the hypothesis set of the file'  
  ↳ evidence: Argument (each step reproducible from the file / ClampedIntegral.lean): (1) `hdecay` quantifies over ALL bounded A,B at ALL d>0 (SpatialSeparation A B d := 0 < d, l.265-269); the proof's own STEP 1-2   
  ↳ fix: (a) L1 now: docstring + header + NARRATIVE disclosure that, since s771, the hypothesis set is inconsistent and the theorem carries no content; retire the 'Both clustering  
  ↳ **verifier:** Two corrections. (1) The finder's step (2) — Ulam/measurable-cardinal principality of the {0,1}-valued PVM, then delta_lambda — is UNNECESSARY and over-scopes the proposed tripwire (b). It suffices that mu(Ioi 0) = 1 with mu {0,1}-valued and sigma-additive: co

### U07__audit — 11 findings (1 major, 5 minor, 5 enhancement)

- **U07__audit-001** [major, conf 95, L1] `PhysProof/Analysis/SpectralTheory/BoundedTransformLift.lean:56-86 (NARRATIVE 'State (session 75` · **confirmed** / novel / fix_ok  
  The module contradicts itself about whether `constructSpectralPVM_domain_scalarMeasure_axiom` is superseded. Seven narrations (header 'State (s755)', §8, §9, §11, §13, the §14 sect  
  ↳ evidence: grep -n 'NOT claimed\|SUPERSESSION CLAIMED\|not yet written' PhysProof/Analysis/SpectralTheory/BoundedTransformLift.lean → 7 'NOT claimed' hits (lines 85, 668, 838, 893, 1233, 1285, 1840) vs 1 'SUPERS  
  ↳ fix: Docstring-only (L1): add a 'State (s771/s775)' entry to the NARRATIVE (converse landed s765, ↔ landed s766, supersession claimed s771 via prop-2026-07-23-002/-001, first-  
  ↳ **verifier:** Line numbers corrected: the 'NOT claimed' hits are 84, 666, 770, 897, 1295, 1840 (not 85/668/838/893/1233/1285/1840); 'not yet written' is :83; 'SUPERSESSION CLAIMED (s771)' is :1379; the theorem is :1389. Fix is right and L1 as stated. Add to the fix: (a) the

### U08__audit — 17 findings (1 major, 9 minor, 7 enhancement)

- **U08__audit-001** [major, conf 95, L1] `PhysProof/Analysis/SpectralTheory/RMKSpectralConstruction.lean:13 (dashboard `desc:`), PhysProo` · **confirmed** / novel / fix_ok  
  The file header still narrates the s739 state: `desc:` ends 'Remaining: multiplicativity → idempotence, σ-additivity, and the dyadic tie T = ∫ λ dE(λ)' and the NARRATIVE says 'Unti  
  ↳ evidence: grep -n 'Remaining: multiplicativity' RMKSpectralConstruction.lean → line 13; grep -n 'State (session 739)' → line 70; the same file at lines 3397-3405 states `boundedBorelPVM_tie` with docstring '**S  
  ↳ fix: Rewrite `desc:` to the closed state (Stage 1 CLOSED s746: all four BorelPVM fields proved, `spectralBorelPVM` constructed, `boundedBorelPVM_tie` proved; §10.16-10.17 spec  
  ↳ **verifier:** As filed. One addition: the same header's line 88 'The axiom is superseded, not discharged: it remains for its legacy consumers and heads to deprecated-with-zero-consumers (Stage 5)' is also stale for the sibling pair - spectral_theorem_axiom and bounded_spect

### U09__audit — 14 findings (1 major, 9 minor, 4 enhancement)

- **U09__audit-003** [major, conf 82, L3] `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean:6750-6786 (HasDenseUniformAnalyticVect` · **partially** / partially / fix_ok  
  The Stage-4 capstone `exists_global_isometry_of_dense_uniform_analytic` needs `HasDenseUniformAnalyticVectorsAbove T |s|` (density of vectors with an analytic orbit of radius > |s|  
  ↳ evidence: Definition at 6784: `Dense (⋃ R ∈ Set.Ioi c, uniformAnalyticVectorSet T R)`; `UniformAnalyticVector T R x := ∃ o : AnalyticOrbit T x, R ≤ o.radius` (542) with `seq_in_domain : ∀ n, seq n ∈ T.domain`.   
  ↳ fix: L1 docstring correction now: replace 'Establishing the predicate for c > 0 is Nelson's heat-operator theorem … the genuinely open content' with an honest statement that t  
  ↳ **verifier:** Downgrade major -> minor. Every Lean statement here is honestly typed and the density is an explicitly named HYPOTHESIS, not a hidden assumption; the non-implication the finding leads with is already stated in the same docstring and in JOURNAL/session-580.md. 

### U10__audit — 15 findings (2 major, 8 minor, 5 enhancement)

- **U10__audit-001** [major, conf 97, L2] `PhysProof/Analysis/UnboundedOperator/DiagonalOperator.lean:389 diagOp_isEssSelfAdjoint; :397 nu` · **confirmed** / novel / fix_needs_change  
  Both theorems are proved by discharging nelson_analytic_vector_ess_self_adjoint_axiom and are the ONLY two carriers of that axiom in the whole repository (census carriers list = th  
  ↳ evidence: Probe (lake env lean, DiagonalOperatorSpectrum imported): `theorem probe (lam) : (diagOp lam).IsEssSelfAdjoint := isEssSelfAdjoint_of_closure_isSelfAdjoint (diagOp_isClosable lam) (diagOp_closure_isSe  
  ↳ fix: L1/L2: add `theorem diagOp_isEssSelfAdjoint_direct (lam) : (diagOp lam).IsEssSelfAdjoint` and `numberOperator_isEssSelfAdjoint_direct` in DiagonalOperatorSpectrum.lean (a  
  ↳ **verifier:** Severity major stands as an under-claim, but it is an AVOIDABLE-DEPENDENCY defect, not a false docstring: DiagonalOperator.lean:379-387's HONESTY NOTE is factually true (the theorem does depend on the axiom and does not retire the general case). Corrected fix 
- **U10__audit-003** [major, conf 90, L3] `PhysProof/Analysis/UnboundedOperator/ClampedIntegral.lean:810 HasMassGap; PhysProof/Analysis/Un` · **confirmed** / novel / fix_needs_change  
  HasMassGap has no vacuum conjunct: nothing requires 0 ∈ σ(T) (e.g. E.pvm.proj {0} ≠ 0). Consequently the headline existence theorem hasMassGap_exists — narrated as 'a mass-gapped q  
  ↳ evidence: ClampedIntegral.lean:810-814 — three conjuncts, none mentions 0 or Iic/singleton 0. DiagonalMassGap.lean:326-331 — witness `diagGapOperator b (fun _ => Δ) |Δ| hM`; hgap discharged by `absurd h.2 (lt_i  
  ↳ fix: (a) L1 (no statement change): strengthen the WITNESS — restate hasMassGap_exists's docstring honestly (constant operator, no vacuum) and add `hasMassGap_exists_with_vacuu  
  ↳ **verifier:** Two corrections and one significant miss. (A) OVER-READ: the PLAIN prose 'energy readings that are either zero or at least Delta' does NOT assert that 0 is attained — it is a fair rendering of the gap conjunct. The actual over-claim in that block is the SVG at

### U11__audit — 14 findings (8 minor, 6 enhancement)


### U12__audit — 17 findings (1 critical, 5 major, 8 minor, 3 enhancement)

- **U12__audit-004** [critical, conf 100, L4] `PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean:2001 (`axiom weighted_stepFun_L2_conve` · **confirmed** / already_handled / fix_needs_change  
  Two KERNEL-REFUTED axioms remain declared; `False` is derivable in the live environment from each, with only the standard three axioms plus the refuted one. Every one of their 45 (  
  ↳ evidence: Probe /tmp/claude-1000/-home-mischa-projects-PhysProof/acb3d66c-5778-40c3-8a24-b89d8a33e7d2/scratchpad/agents/U12/probe1.lean: `theorem U12_probe_false_1 : False := weighted_stepFun_L2_convergence_gen  
  ↳ fix: Known and registered, but a declared inconsistent axiom is always a defect: execute prop-2026-08-08-005 — migrate the remaining carriers to `pvmBorelOpB` (the s902 recons  
  ↳ **verifier:** Three corrections. (1) autonomy_level L4 is wrong: this is not a discretionary deletion needing an ask — it is already authorized (prop-2026-08-08-005 approved + s826 standing authorization recorded in DIRECTIVES.md) and scheduled as road-2026-08-26-001 unit U
- **U12__audit-001** [major, conf 95, L1] `PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean:1-75 (@dashboard header, NARRATIVE, mo` · **confirmed** / novel / fix_ok  
  The file header narrates a session-157 state that no longer holds: `diffRationale` lists 'Sorrys: stepApprox_convergence (file ordering + inner CauchySeq), integralBounded_indicato  
  ↳ evidence: grep -c 'sorry' on proof terms in the file: 0 sorry tokens (only prose). `stepApprox_convergence` (line 3658) is proved from the KERNEL-REFUTED axiom `weighted_stepFun_L2_convergence` (line 2001), not  
  ↳ fix: Rewrite the dashboard `desc`/`diffRationale` and the NARRATIVE/module-doc paragraphs to the s902 state: zero sorrys; two kernel-refuted axioms retained under prop-2026-08  
  ↳ **verifier:** Two corrections to the finding's own text. (1) The dashboard `desc:` line (8) ALREADY carries the s771 move note ('SpectralMeasure/HasMassGap/JointSpectralMeasure moved out to ClampedIntegral.lean'); only the module-doc bullet at line 33 is stale on that point
- **U12__audit-002** [major, conf 97, L1] `PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean:3012-3045 (docstring of `weighted_step` · **confirmed** / partially / fix_ok  
  Docstring asserts 'This continuous variant is what `cauchySeq_stepApprox_fixed` uses' and that the measurable variant 'remains a Mathlib-debt axiom (Lebesgue differentiation for fi  
  ↳ evidence: grep -rn 'weighted_stepFun_L2_convergence_continuous' PhysProof --include='*.lean' → only PVMIntegration.lean:1808 (prose) and 3045 (declaration). `cauchySeq_stepApprox_fixed` body (1260-1720) uses He  
  ↳ fix: L1: correct the docstring (the measurable variant is REFUTED; nothing consumes this theorem). Better (see U12__audit-004): make it load-bearing by re-proving `cauchySeq_s  
  ↳ **verifier:** The fix's route (b) collides with U12__audit-011(a): `weighted_stepFun_L2_convergence_continuous` ALSO binds `(C) (hC : 0 ≤ C) (hf : ∀ t, ‖f t‖ ≤ C)` and its own in-proof comment at 3056-3057 says so explicitly ('Suppress unused-binder lints for hC, hf, C (kep
- **U12__audit-005** [major, conf 95, L3] `PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean:5651 `integralBounded_indicatorBdd_ten` · **confirmed** / novel / fix_ok  
  A theorem whose whole body is the application of a KERNEL-REFUTED axiom is counted in the headline 'done' 657 as `axiom_discharged`, not held out as `warrant_empty`. The classifier  
  ↳ evidence: python join of .sorry-db × .axiom-closure-census.json: the only done, non-genuine, non-warrant record whose closure carries a refuted axiom is `theorem integralBounded_indicatorBdd_tendsto` (proof_kin  
  ↳ fix: In `classify-proof-kind.py`, test `warrant_empty` before `specified`/`axiom_discharged` (a kernel refutation outranks a form verdict), or equivalently make `headline_done  
  ↳ **verifier:** Fix is correct as written. Add the second-order consistency list, which the finding omits and which the s888 landing shows is long: moving 657->656 / 79->78 / warrant_empty 13->14 must also move CLAUDE.md's identity line ('Done: 657 — 557 genuine · 79 axiom-di
- **U12__audit-006** [major, conf 92, L3] `.sorry-db records for PhysProof/Analysis/UnboundedOperator/Semigroup.lean lines 1066-3700 (hill` · **confirmed** / novel / fix_needs_change  
  Eleven PROVED, pure-kernel theorems (the whole Hille–Yosida / Lumer–Phillips arc) are recorded in .sorry-db only as `done / stale` records pointing at Semigroup.lean lines beyond t  
  ↳ evidence: python: records with file Semigroup.lean and proof_kind stale listed above; records with 'HilleYosida' in file: none. grep '^theorem hille_yosida\b' HilleYosida.lean:2735; grep -c assert_no_sorry Hill  
  ↳ fix: Re-point the eleven records to HilleYosida.lean (file+line) so the classifier can find the declarations and bucket them `genuine` (two of them are `private` — `exp_diff_b  
  ↳ **verifier:** Two corrections. (1) The expected effect is +11 genuine, not '+9..11' — none of the 11 is in specified/axiom_discharged/warrant_empty, and the two `private` ones are no obstacle: the census already carries `_private.…` mangled names (e.g. the private integralB
- **U12__audit-007** [major, conf 97, L1] `PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean:6389-6427 (auto-generated sorry regres` · **confirmed** / partially / fix_needs_change  
  The guard block narrates a state that no longer exists ('stepApprox_convergence (sorry)', 'skip: transitive sorry via stepApprox_convergence', 'weighted_stepFun_L2_convergence is i  
  ↳ evidence: grep -n 'sorry' on proof positions: none in PVMIntegration.lean. Lines 6425-6427 `assert_no_sorry ProjectionValuedMeasure.weighted_stepFun_L2_convergence` etc.; line 2001 `axiom weighted_stepFun_L2_co  
  ↳ fix: Replace the three vacuous `assert_no_sorry` lines with positive controls `assert_uses_axiom_matching stepApprox_convergence uses "…weighted_stepFun_L2_convergence"` (so t  
  ↳ **verifier:** Downgrade severity major -> minor, and change the fix from REPLACE to ADD. Deleting the three `assert_no_sorry` lines removes a real sorryAx guard on `stepApprox_convergence` and `integralBounded_indicatorBdd_tendsto` (only the axiom line is vacuous). The righ

### U13__audit — 11 findings (1 critical, 2 major, 4 minor, 4 enhancement)

- **U13__audit-001** [critical, conf 97, L3] `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean:844 constructSpectralPVM_domain_scala` · **confirmed** / partially / fix_needs_change  
  The live axiom set is INCONSISTENT: `False` is derivable in the current environment from `constructSpectralPVM_domain_scalarMeasure_axiom` plus the in-tree self-adjoint operator `d  
  ↳ evidence: Probe (read-only, importing SpectralTheorem + DiagonalOperatorMaximal):
  theorem U13_false : False := exists_selfAdjoint_proper_domain_yields_false (diagOpMax (fun k : ℕ => (k : ℝ))) (diagOpMax_isSel  
  ↳ fix: (1) Register `constructSpectralPVM_domain_scalarMeasure_axiom` in `.refuted-axioms.json` with refutation_decls [pushforward_secondMoment_set_eq_univ, domain_secondMoment_  
  ↳ **verifier:** UNCHANGED IN SUBSTANCE (confirmed critical, independently reproduced). Two corrections. (a) DROP the proposal to land an unconditional `theorem : False` in-tree: no such declaration exists anywhere in PhysProof today (all ~18 refutations are hypothesis-form pe
- **U13__audit-002** [major, conf 92, L1] `PhysProof/Analysis/UnboundedOperator/SpectralGeneralCaseAudit.lean:1004-1010 (§14c header), :12` · **confirmed** / novel / fix_ok  
  The section narrates 'PVMRepresentsC DOES pin its PVM' on atomic PVMs and 'non-uniqueness of the representing PVM is EQUIVALENT to the existence of a dyadic twin', but only one dir  
  ↳ evidence: grep -rn AgreeOnDyadicCells PhysProof --include='*.lean' | grep -v SpectralGeneralCaseAudit → only a prose mention in AntiunitaryFunctionalCalculus.lean:186; no theorem anywhere has hypotheses (PVMRep  
  ↳ fix: Docstring/L1: reword §14 to 'a dyadic twin SUFFICES for non-uniqueness' and §14c/§14e to 'dyadic twins of an atomic PVM coincide, so the twin route to a second witness is  
  ↳ **verifier:** CONFIRMED, substance unchanged, locations corrected: SpectralGeneralCaseAudit.lean:645-647 ('*exactly* the problem'), :817-818 (docstring '*equivalent*'), :971 ('does pin its PVM'), :1234 ('on atomic PVMs it pins'). Only the sufficiency direction is landed - A
- **U13__audit-003** [major, conf 95, L1] `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean:88-125 (REFERENCES block) and PhysPro` · **confirmed** / novel / fix_needs_change  
  Several REFERENCES entries carry DOIs that resolve to unrelated works — a fabrication-axis defect in the module's citation surface. 'Reed & Simon Vol. I, Sec. VII.2 → doi 10.6028/n  
  ↳ evidence: crossref: https://api.crossref.org/works/10.6028/nbs.ir.84-3000 → title 'Materials studies for magnetic fusion energy applications at low temperatures - VII', authors R P Reed, N J Simon, NBS 1984. ht  
  ↳ fix: L1: delete the mis-resolved DOI lines (keep the Reed & Simon chapter DOI 10.1016/b978-0-12-585001-8.50004-0, which is plausible), or replace with the correct identifiers   
  ↳ **verifier:** CONFIRMED, four fabricated DOIs (one duplicated across two files), not the six the finder listed. DELETE OR CORRECT: SpectralMeasure.lean:96-98 'Reed & Simon Vol. I, Sec. VII.2' -> 10.6028/nbs.ir.84-3000 is an NBS 1984 magnetic-fusion materials report by R. P.

### U14__audit — 12 findings (3 major, 6 minor, 3 enhancement)

- **U14__audit-001** [major, conf 97, L3] `PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean:2031 spectralGenerator_extends; PhysPro` · **confirmed** / partially / fix_needs_change  
  The six forward-Stone theorems are classified warrant-empty (.warrant-empty-report.json, .sorry-db proof_kind=warrant_empty) ONLY because of the binder `hE : E.Represents A hsa`, w  
  ↳ evidence: Probe /tmp/.../scratchpad/agents/U14/probe1.lean: re-proving spectralGenerator_extends and spectralGenerator_restriction verbatim without `hE` typechecks and `#print axioms` gives [propext, Classical.  
  ↳ fix: Delete the `hE : E.Represents A hsa` binder from spectralGenerator_extends, spectralGenerator_restriction, stones_theorem_forward and their three _unconditional companion  
  ↳ **verifier:** Same defect, same fix, but the fix must also update: (1) PhysProof/Analysis/UnboundedOperator/SpectralGeneralCaseAudit.lean:1455-1460 -- the s833/s834 partition text calling the Stone block 'the only one with no zero-consumer shortcut, and the one whose migrat
- **U14__audit-002** [major, conf 92, L3] `PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean:3359 stones_theorem_unconditional (and ` · **confirmed** / already_handled / fix_needs_change  
  stones_theorem_unconditional is recorded as proof_kind `genuine` although for every non-subsingleton H its entire content is `stones_theorem_bijection_nontrivial_axiom hSub` -- the  
  ↳ evidence: Probe: `#print axioms stones_theorem_unconditional` = [propext, Classical.choice, stones_theorem_bijection_nontrivial_axiom, Quot.sound]. .sorry-db: {name: 'theorem stones_theorem_unconditional', proo  
  ↳ fix: Reclassify to axiom-discharged in .sorry-db (or extend detect-axiom-discharge.py to catch `by_cases ...; exact axiom` where one branch is the whole nontrivial case -- the  
  ↳ **verifier:** Downgrade from 'major undetected taxonomy defect' to 'open level-2 decision, expiring today, that the audit should re-surface'. Cite prop-2026-08-08-001 (open, s798) and prop-2026-08-05-002 (approved 2026-08-06, option (b) + 'part of the full reclassification 
- **U14__audit-003** [major, conf 90, L2] `PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean:2966 stones_theorem_bijection_nontrivia` · **partially** / partially / fix_needs_change  
  (a) Docstring is stale: it says 'spectralGenerator_extends is a sorry'd dominated-convergence step' and 'stones_theorem_forward takes a hypothesis about Stone quotient convergence'  
  ↳ evidence: Lines 2942-2946 (stale sorry claim) vs assert_no_sorry stone_quotient_tendsto at 2326. Lines 2957-2965 and 3011-3016 (Mathlib-gated retirement). MathLibDebt.lean:270-279. Probe probe_forward_eq pure k  
  ↳ fix: Rewrite the retirement plan in both places: (1) prove `StronglyContUnitaryGroup.ext_of_generator_eq (h : G₁.generator = G₂.generator) : G₁ = G₂` in StonesTheorem.lean (~2  
  ↳ **verifier:** Split into three items of different weight. (i) L1, uncontested: fix the false clause at StonesTheorem.lean:2944-2946 ('spectralGenerator_extends is a sorry'd dominated-convergence step' -- it is sorry-free and its hypothesis is discharged at the spectral grou

### U15__audit — 20 findings (7 major, 11 minor, 2 enhancement)

- **U15__audit-001** [major, conf 92, L3] `PhysProof/Axioms/MathLibDebt.lean:1744 piHbarHalfJouleSeconds; :1767 margolus_levitin_action_lo` · **confirmed** / novel / fix_ok  
  The Margolus-Levitin LOWER-bound axiom is stated against a constant ROUNDED UP past the true value. pi*hbar/2 = h/4 = 6.62607015e-34/4 = 1.6565175375e-34 J*s EXACTLY (h is exact un  
  ↳ evidence: python3: math.pi*1.054571817e-34/2 = 1.65651753648502e-34; 1.0545*1.5708 = 1.6564086. Probe (scratchpad/agents/U15/probe1.lean) compiled: theorem ml_axiom_excludes_saturating_datum : ¬ ArisesFromOrtho  
  ↳ fix: Redefine piHbarHalfJouleSeconds as the exact SI value h/4 = (662607015 : ℝ)/10^8 * 10^-34 / 4 (still norm_num-friendly), or at minimum 16565/10000 * 10^-34 (rounded down)  
  ↳ **verifier:** Confirmed, severity major stands. One scope caveat the fix should state: because ArisesFromOrthogonalizingEvolution is an uninterpreted axiom-declared predicate, the falsity is at the INTENDED interpretation and is not kernel-detectable (the s801 docstring at 
- **U15__audit-002** [major, conf 97, L1] `PhysProof/Axioms/MathLibDebt.lean:462-484 entry "mathlib_debt_limit_kernel_weak_star"` · **confirmed** / novel / fix_ok  
  The build-queue registry lists mathlib_debt_limit_kernel_weak_star as an outstanding Layer-3 axiom with a NEW ~250 LOC WeightedBanachAlaoglu.lean retirement plan. The axiom was DEL  
  ↳ evidence: grep -rnE 'axiom\s+mathlib_debt_limit_kernel_weak_star' PhysProof → no hits; PhysProof/Physics/QFT/Constructive/ThermodynamicLimit.lean:871 '⚠ RETIRED s803', :993 theorem limit_kernel_weak_star, :1015  
  ↳ fix: Convert the string entry into a RETIRED comment (house convention, cf. the s476 courant_fischer note at :673-681) pointing at limit_kernel_weak_star and the s803 'defect   
  ↳ **verifier:** Confirmed as stated. Two additions: (i) the entry is doubly stale -- its plan says 'Builds on Mathlib's WeakDual ... extracts a weak-* limit point', but limit_kernel_weak_star is proved from its OWN hypotheses with assert_pure_kernel and needs no Banach-Alaogl
- **U15__audit-003** [major, conf 95, L1] `PhysProof/Axioms/MathLibDebt.lean:179 mathlibDebtItems (missing entries)` · **confirmed** / novel / fix_ok  
  Two live axioms carrying the registry's own `mathlib_debt_` prefix -- mathlib_debt_limit_cluster_decomposition and mathlib_debt_limit_temperedness (ThermodynamicLimit.lean:1241, :1  
  ↳ evidence: grep -rnE 'axiom\s+mathlib_debt_limit_(cluster_decomposition|temperedness)' PhysProof → ThermodynamicLimit.lean:1241, :1283; grep -c in MathLibDebt.lean → 0. .axiom-closure-census.json carriers: PhysP  
  ↳ fix: Add both names to mathlibDebtItems with a charter Layer-11 retirement plan (Glimm-Jaffe Ch. 18.4 uniform cluster estimates; OS temperedness bound) naming ThermodynamicLim  
  ↳ **verifier:** Confirmed. Stronger than the finder stated: both axioms' OWN docstrings open '**Mathlib-debt axiom (session 257):**' (ThermodynamicLimit.lean:1220, :1266) with a concrete route (Glimm-Jaffe Ch.18.4 uniform cluster estimates; Reed-Simon I Sec.V.3 uniform Schwar
- **U15__audit-004** [major, conf 94, L1] `PhysProof/Axioms/MathLibDebt.lean:474-530 (horizontalLift_ode_* commentary) and :540-552 (pathV` · **confirmed** / novel / fix_ok  
  The s787 commentary block says the horizontalLift_ode_existence/uniqueness pair 'are listed here for #print axioms continuity', 'remain undischarged', and 'have live consumers'. No  
  ↳ evidence: grep -n horizontalLift_ode PhysProof/Axioms/MathLibDebt.lean → lines 542,550,582 (comments only); grep -rnE 'axiom\s+horizontalLift_ode' PhysProof → none; Connection.lean:1548 '`horizontalLift_ode_exi  
  ↳ fix: Rewrite :474-530 as a RETIRED/REFUTED note recording the s840 deletion for joint inconsistency (the s840 horizontalLift class the audit brief cites), and move "pathVeloci  
  ↳ **verifier:** Confirmed. Line range correction: the stale s787 commentary block runs MathLibDebt.lean:485-536 (RECLASSIFICATION marker at :491, 'Superseded retirement plan' at :527), not :474-530; the pathVelocity entry is :538-556. Already-handled context the finder should
- **U15__audit-007** [major, conf 95, L2] `PhysProof/Axioms/MathLibDebt.lean:1044-1055 entry "integralBounded_indicatorBdd_tendsto_axiom" ` · **confirmed** / partially / fix_needs_change  
  The registry lists integralBounded_indicatorBdd_tendsto_axiom as an ordinary 'Charter Layer 1 (functional analysis)' build-queue item with a SUPERSEDE retirement plan and never say  
  ↳ evidence: .refuted-axioms.json axioms[]: weighted_stepFun_L2_convergence (refuted s800/s801/s902) and integralBounded_indicatorBdd_tendsto_axiom (refuted s803); grep -n 'refut' MathLibDebt.lean hits only lines   
  ↳ fix: Move "integralBounded_indicatorBdd_tendsto_axiom" out of mathlibDebtItems into a dedicated REFUTED block (or a third registry list `refutedAxiomItems` mirroring .refuted-  
  ↳ **verifier:** Confirmed on facts; handled=partially. prop-2026-08-12-012 (OPEN, s822) is exactly this defect class -- 'Detect prose that calls a REFUTED axiom debt' -- and prop-2026-08-12-014 (OPEN, s829) is its measured design. Two things make this finding still worth fili
- **U15__audit-008** [major, conf 93, L1] `PhysProof/Axioms/MathLibDebt.lean:181-182 (SymmetricPower_/ExteriorPower_normedAddCommGroup_inn` · **confirmed** / partially / fix_ok  
  `mathlibDebtCount` is documented as 'Number of outstanding Mathlib debt items' and evaluates to 62, but at least 6 of the 62 strings name no live axiom: the two Sym/Ext inner-produ  
  ↳ evidence: grep -rnE 'axiom\s+(SymmetricPower_normedAddCommGroup_innerProductSpace|ExteriorPower_normedAddCommGroup_innerProductSpace|pathVelocity_const_coords|freeScalarField_spectralMeasureH_axiom)' PhysProof   
  ↳ fix: Pick one convention (recommend: REMOVE retired names from the live list and keep a `retiredDebtItems : List String` for #print-axioms/tooling continuity), drop the six ph  
  ↳ **verifier:** Confirmed at exactly 6/62 (9.7%). Already-handled context to cite: s797 Bundle A (commit 2f7eb23e3) already ran one de-phantom pass, 'debt ledger 74 -> 63 real entries', and approved prop-2026-08-04-005 covers a DIFFERENT phantom mechanism (the loader harvesti
- **U15__audit-011** [major, conf 93, L2] `PhysProof/Axioms/MathLibDebt.lean:1104-1131 (frontierResearchItems docstring) and all 58 entrie` · **confirmed** / partially / fix_needs_change  
  The frontier registry says its items 'encode deliberately deferred research-frontier physics statements' that 'are not removable placeholders' and can only retire 'when the underly  
  ↳ evidence: grep -nE 'opaque (BarrettCraneAmplitudeHolds|ElitzurTheoremHolds|HolographicPrincipleHolds) : Prop' + the following-line `axiom ....placeholder` in SpinfoamModel.lean:240-241, SymmetryBreaking.lean:68  
  ↳ fix: Rewrite the frontier docstring honestly: these are NAMED PLACEHOLDERS whose only content is the citation in the comment; state explicitly that consumers are inhabitation-  
  ↳ **verifier:** Confirmed on structure and on the docstring contradiction; handled=partially and the fix needs two changes. (1) The classification half is already partly addressed: approved prop-2026-08-20-002 created the inhabitation-only proof-kind (executed s888 as D3 of p

### U16__audit — 11 findings (2 major, 7 minor, 2 enhancement)

- **U16__audit-001** [major, conf 96, L3] `PhysProof/Bridge/QuantumInfoBridge.lean:169-178 (structure PhysProof.Bridge.PVMFiniteOutcome)` · **confirmed** / novel / fix_ok  
  PVMFiniteOutcome is neither a PVM nor a POVM. Its four fields (proj / isProjection / orthogonal / complete) demand only that the operators be a family of mutually annihilating IDEM  
  ↳ evidence: Kernel-checked counterexample (probe /tmp/claude-1000/-home-mischa-projects-PhysProof/acb3d66c-5778-40c3-8a24-b89d8a33e7d2/scratchpad/agents/U16/p5.lean, run with `lake env lean`, exit 0). H2 := Eucli  
  ↳ fix: Add the missing field, preserving (indeed restoring) statement strength: `selfAdjoint : forall i, IsSelfAdjoint (proj i)` (or, matching the in-house convention, `self_adj  
  ↳ **verifier:** Unchanged in substance. Two precisions. (1) 'the named next step ... is FALSE ... and cannot be proved' should read: a FAITHFUL bridge (one whose POVM mats correspond to the PVMFiniteOutcome's proj) cannot be proved -- a degenerate total function PVMFiniteOutc
- **U16__audit-003** [major, conf 92, L3] `PhysProof/Bridge/QuantumInfoBridge.lean:193-210 (structure InformationMassGap), with lines 9, 3` · **confirmed** / partially / fix_ok  
  `InformationMassGap` carries no information-theoretic content whatsoever. Its full data is (gap : R, 0 < gap, decayRate : R, prefactor : R, 0 <= prefactor). There is no Hilbert spa  
  ↳ evidence: `#print InformationMassGap` (probe .../agents/U16/p1.lean) shows exactly five fields, all real numbers and order facts -- no operator, no measure, no region. `grep -n 'HasMassGap\|UnboundedOperator\|P  
  ↳ fix: Two honest options, both preserving strength. (a) Demote the prose: retitle the docstring to say plainly that `InformationMassGap` records the two PARAMETERS of an assume  
  ↳ **verifier:** Claim stands. Three corrections that change the fix's cost, not its direction. (1) REACH IS SOURCE-ONLY: the JS node registry entry at dashboard/src/html/client-app.js:6439 carries no `relevance:` and no `diffRationale:` field at all, so the area-law sentence 

### U17__audit — 10 findings (2 major, 6 minor, 2 enhancement)

- **U17__audit-001** [major, conf 92, L1] `PhysProof/CategoryTheory/CechSetCohomology.lean:334-364 (IsTwoCocycle / coboundaryOfOne / H2Non` · **confirmed** / partially / fix_needs_change  
  The degree-2 layer is NOT a cochain complex for the nonabelian coefficient group the module actually uses. `coboundaryOfOne g` (line 330) is not in general an `IsTwoCocycle` (line   
  ↳ evidence: Kernel probe /tmp/claude-1000/-home-mischa-projects-PhysProof/acb3d66c-5778-40c3-8a24-b89d8a33e7d2/scratchpad/agents/U17/probe3.lean compiles (EXIT=0, warnings only) and proves `coboundaryOfOne_not_is  
  ↳ fix: Preserve every statement; add the two missing facts and stop over-reading the predicate. (1) Add `coboundaryOfOne_isTwoCocycle` for `[CommGroup Γ]` (~10 LOC, the exponent  
  ↳ **verifier:** MINOR (was major). CechSetCohomology.lean: `coboundaryOfOne` (line 330) has no delta-squared=0 lemma, unlike its degree-1 sibling `coboundaryOfZero_isOneCocycle` (line 276), and no such lemma is possible for the nonabelian Gamma = Equiv.Perm ProofKind that bot
- **U17__audit-002** [major, conf 95, L1] `PhysProof/CategoryTheory/CechSetCohomology.lean:113-115 (module header, Honesty notes)` · **confirmed** / novel / fix_ok  
  The module header's honesty note deflects the nonabelian degree-2 worry with 'the degree-1 layer, **where the witness lives**, is standard nonabelian Čech.' That was true when writ  
  ↳ evidence: File lines 113-115: 'For **nonabelian** `Γ` the degree-2 cocycle identity below is a fixed composition-order convention (nonabelian H² is delicate); the degree-1 layer, where the witness lives, is sta  
  ↳ fix: Rewrite the honesty note to: 'the degree-1 layer is standard nonabelian Čech; the degree-2 layer, where the s713 TetrahedronWitness lives, uses a fixed composition-order   
  ↳ **verifier:** MINOR (was major). CechSetCohomology.lean:113-115's honesty note still says the degree-2 identity is 'a fixed composition-order convention' while 'the degree-1 layer, where the witness lives, is standard nonabelian Cech'. Since s713 there is a SECOND witness, 

### U18__audit — 8 findings (2 major, 4 minor, 2 enhancement)

- **U18__audit-001** [major, conf 93, L3] `PhysProof/Combinatorics/MoserSpindle.lean:342 `recorded_bounds_are_not_tight` (docstring 335-34` · **confirmed** / already_handled / fix_needs_change  
  `recorded_bounds_are_not_tight : (4 : ℕ) < 5 ∧ (5 : ℕ) < 7 := by decide` is a bare numeral tautology that mentions neither χ(ℝ²), nor the Moser spindle, nor any declaration in this  
  ↳ evidence: Probe /tmp/claude-1000/-home-mischa-projects-PhysProof/acb3d66c-5778-40c3-8a24-b89d8a33e7d2/scratchpad/agents/U18/probe1.lean, `lake env lean` output: "theorem PhysProof.Combinatorics.recorded_bounds_  
  ↳ fix: Replace the numeral tautology with statements that actually carry the gap, as honest sorrys (the WITNESS-DEPTH `_unconditional` convention): `theorem chromatic_number_of_  
  ↳ **verifier:** Severity major CONFIRMED (matches the landed L-009 corrected severity). Location: PhysProof/Combinatorics/MoserSpindle.lean:348 `recorded_bounds_are_not_tight` (docstring :342-347). Five in-file over-description sites: :79 (NARRATIVE 'records the gap rather th
- **U18__audit-002** [major, conf 95, L3] `PhysProof/Combinatorics/MoserSpindle.lean:327 `chromatic_number_of_plane_ge_four` (docstring 31` · **confirmed** / already_handled / fix_needs_change  
  The file's headline theorem is named `chromatic_number_of_plane_ge_four` and the dashboard header advertises it as 'Together: the chromatic number of the plane is at least 4', but   
  ↳ evidence: Source lines 327-331 show the body is `⟨moser_edges_are_unit_distance, moser_spindle_not_3_colorable⟩` with the statement `(∀ e ∈ moserEdges, sqDist (moserPoints e.1) (moserPoints e.2) = 1) ∧ (¬ ∃ c :  
  ↳ fix: Add the real bound to the file, exactly as the probe proves it, and make it — not the conjunction — the theorem the name `chromatic_number_of_plane_ge_four` denotes: `the  
  ↳ **verifier:** Severity major CONFIRMED. Location: PhysProof/Combinatorics/MoserSpindle.lean:337 `chromatic_number_of_plane_ge_four` (docstring :329-336; @dashboard desc :10; PLAIN gloss :124; Main-results row :161). Fix: add, and give the name `chromatic_number_of_plane_ge_

### U19__audit — 17 findings (4 major, 9 minor, 4 enhancement)

- **U19__audit-001** [major, conf 92, L1] `PhysProof/Computable/HydrogenSpectrum.lean:11-15 (@dashboard `relevance`, 'from first principle` · **confirmed** / novel / fix_ok  
  The dashboard-visible `relevance` field asserts the file can 'derive the hydrogen ground state energy (-13.6 eV), harmonic oscillator energy levels, and particle-in-a-box spectrum   
  ↳ evidence: `grep -c 'Schrodinger\|eigen\|Hamiltonian' PhysProof/Computable/HydrogenSpectrum.lean` = 0. The whole module is 4 defs + 6 theorems over hardcoded rationals. The project's own sibling lock is explicit  
  ↳ fix: L1 docstring edit at both sites: replace 'derive ... from first principles' with the true claim -- 'evaluates the closed-form Bohr/oscillator/box spectra as exact rationa  
  ↳ **verifier:** Same defect, two corrections. (1) The literal is at line 121, not 116. (2) The over-claim has a second live surface: the published module paper repeats it twice - 'If the machinery cannot recover $-13.6$ eV from first principles, it has no hope of extracting a
- **U19__audit-002** [major, conf 95, L2] `Papers/modules/PhysProof_Computable_HydrogenSpectrum.html (definition of the transition energy;` · **confirmed** / novel / fix_ok  
  The PUBLISHED module paper still carries the sign-inverted transition definition that session 889 fixed in Lean, and the formula it prints is self-contradictory. It states: 'The tr  
  ↳ evidence: Probe: `#eval hydrogenTransition 2 1` = `408171/40000` = +10.204275 (positive), whereas the paper's formula gives -408171/40000. The in-file s889 comment (HydrogenSpectrum.lean:135-142) records exactl  
  ↳ fix: Regenerate the module paper from the post-s889 source (L2: it is a published artifact under Papers/ and mirrored in .papers-db). The corrected sentence: 'Delta E(n_u,n_l)  
  ↳ **verifier:** Confirmed as written; two additions. (1) Severity is if anything understated: the page is live, not just on disk - `.papers-db` is pushed to KV as `paper:<path>` (scripts/deploy-dashboard.sh:625-645) and served by `/api/paper` (dashboard/src/api/routes.js:942-
- **U19__audit-003** [major, conf 94, L2] `Papers/modules/PhysProof_Computable_HydrogenSpectrum.html (section 'Computed Values and Their E` · **confirmed** / novel / fix_needs_change  
  The published paper claims the module's #eval outputs 'reproduce the Rydberg-series lines to six significant figures across the Lyman, Balmer, and Paschen bands'. This is false by   
  ↳ evidence: HydrogenSpectrumTest.lean:419-421: infinite-mass Bohr Lyman-alpha = 121.50221 nm, reduced-mass = 121.56838 nm, against the NIST datum near 121.567 nm -- the first two digits agree, the third does not.  
  ↳ fix: L2 paper regeneration: replace with 'reproduce the Rydberg-series lines to three significant figures; the residual 5.4e-4 is the reduced-mass correction, and the infinite  
  ↳ **verifier:** Confirmed, but the REPLACEMENT number in the proposed fix is itself imprecise and would swap one wrong precision claim for another. Digit-by-digit: Lyman-alpha 121.50221 vs 121.56701 agrees to FOUR significant figures; Balmer-alpha 656.11194 vs 656.460 to thre
- **U19__audit-005** [major, conf 93, L2] `Papers/modules/PhysProof_Computable_HydrogenSpectrum.html, section 'Validation: Computation Aud` · **confirmed** / novel / fix_ok  
  The published paper documents, as content OF THIS MODULE, three `Measurement` records and three consistency theorems that no longer exist anywhere: it names the ground-state record  
  ↳ evidence: HydrogenSpectrum.lean:255-267 is now a docstring recording the move: 'The three Bohr-model Measurement records that lived here through session 888 ... moved to PhysProof/Validation/ParticlePhysics/Hyd  
  ↳ fix: L2 paper regeneration. The replacement section should describe the honest post-s889 architecture: the module computes, `Validation/ParticlePhysics/HydrogenSpectrumTest.le  
  ↳ **verifier:** Confirmed, with one number corrected: the '+-0.01 eV' the finder lists among the 'wrong numbers' is NOT wrong - the moved records still carry `uncertainty := 1 / 100` (HydrogenSpectrumTest.lean:249/268/285). What s889 changed is (a) the location and (b) the co

### U20__audit — 32 findings (1 critical, 9 major, 19 minor, 3 enhancement)

- **U20__audit-021** [critical, conf 92, L1] `PhysProof/Foundations/Units.lean:48-52 (header '## Connection to Yang-Mills') and 104-119 (NARR` · **confirmed** / novel / fix_ok  
  Units.lean's header and NARRATIVE still assert the exact compile-time guarantee that session 739 corrected AWAY in the sibling file. The header ends 'Type-safe units catch sign and  
  ↳ evidence: Units.lean line 52: 'Type-safe units catch sign and dimension errors at compile time.' Units.lean NARRATIVE (lines ~114-118): '... all of which are enforced by this type system at definition time rath  
  ↳ fix: (a) Header line 52 → 'Type-safe units make dimension mismatches non-elaborating; they say nothing about metric signature or sign conventions (see `Foundations/Convention.  
  ↳ **verifier:** SEVERITY DOWNGRADE critical -> major. Nothing here is false about the kernel: `Quantity` really is a rigid structure since s739 and the narrow guarantee holds. What is wrong is over-broad prose in one file contradicted by audited prose in its sibling -- the s7
- **U20__audit-001** [major, conf 92, L3] `PhysProof/Foundations/ReversibleComputation.lean:299 theorem bennett_reversibility` · **confirmed** / partially / fix_ok  
  `bennett_reversibility` is counted as proof_kind="genuine" in `.sorry-db` while its OWN docstring declares it closed by a degenerate constant witness that formalizes none of Bennet  
  ↳ evidence: File lines 285-292 (the 2026-08-06 honesty note): 'The existential quantifies over ALL `f : ℕ → ℕ`, so it is closed by the degenerate witness `init := f`, `steps := []` — the machine starts already ho  
  ↳ fix: Add an entry to `.inhabitation-only.json` naming `bennett_reversibility` with the reason quoting its own 2026-08-06 honesty note; the headline count drops by 1 in the hon  
  ↳ **verifier:** Fix is right and preserves strength (registry entry, no weakening, no deletion). Two things the finding omits: (a) AUTONOMY -- adding an entry moves a decl out of `genuine` and is L3 by META/mode-b-triage-s858.md's own closing line ('Moving members out of genu
- **U20__audit-002** [major, conf 88, L3] `PhysProof/Foundations/ReversibleComputation.lean:336 theorem unitary_is_reversible` · **partially** / novel / fix_needs_change  
  'Bridge 7: Unitary operators are reversible (bijective)' takes a `LinearIsometryEquiv` as hypothesis and concludes `Function.Bijective`. A `≃ₗᵢ` IS a bijection by construction, so   
  ↳ evidence: Lines 336-341: `theorem unitary_is_reversible {H} [NormedAddCommGroup H] [InnerProductSpace ℂ H] (U : H ≃ₗᵢ[ℂ] H) : Function.Bijective U := by exact U.bijective`. The `Equiv` field of `LinearIsometryE  
  ↳ fix: Restate the bridge from the adjoint identity rather than from an equivalence: `theorem unitary_is_reversible (U : H →L[ℂ] H) (h : ContinuousLinearMap.adjoint U ∘L U = 1 ∧  
  ↳ **verifier:** Severity major -> minor; category conditional-form -> trivial-bridge / docstring-overclaim. Fix direction (add the adjoint-hypothesis version, keep the one-liner as a `_of_equiv` corollary) is a genuine strengthening and preserves the existing statement -- but
- **U20__audit-004** [major, conf 96, L1] `PhysProof/Foundations/Convention.lean:96-122 (NARRATIVE block)` · **confirmed** / partially / fix_ok  
  The NARRATIVE block still carries the exact signature attribution that session 797 corrected in the REFERENCES block of the SAME file: it says PhysProof follows 'Peskin and Schroed  
  ↳ evidence: Line ~104 NARRATIVE: 'following Peskin and Schroeder's conventions rather than the (+,-,-,-) signature used by Weinberg and much of the general relativity literature'. Lines 80-88 REFERENCES: 'Peskin   
  ↳ fix: Edit the NARRATIVE sentence to 'following Weinberg's (-,+,+,+) convention rather than the (+,-,-,-) signature used by Peskin & Schroeder', matching the s797-corrected REF  
  ↳ **verifier:** Fix is correct and L1 (pure docstring). Add one coupled surface the finding misses: the NARRATIVE block is cached and served to the dashboard, and s845 wired scripts/evict-stale-narratives.py into the close-out precisely so an in-source narrative edit does not
- **U20__audit-011** [major, conf 88, L1] `PhysProof/Foundations/CellularAutomata.lean:216-222 def CellularAutomaton.IsReversible (docstri` · **confirmed** / novel / fix_ok  
  The `IsReversible` docstring justifies invertibility with a false reason: 'For finite configurations, injective ↔ bijective (by pigeonhole), so reversible CAs are invertible: you c  
  ↳ evidence: Line 174 `abbrev Configuration (S : Type*) := ℤ → S` — the index set is ℤ, not a Finset. Line 221 of the docstring: 'For finite configurations, injective ↔ bijective (by pigeonhole), so reversible CAs  
  ↳ fix: Replace the sentence with the honest version: 'For CA global maps on the full shift ℤ → S with S finite, injectivity implies surjectivity — this is Hedlund's theorem (196  
  ↳ **verifier:** Severity major upheld: PhysProof treats in-file 'X because Y' stated reasons as first-class audit targets (the s787/s820 lesson), and this is a false stated reason in a foundational docstring. Fix is correct and L1. The optional honest-open companion `hedlund_
- **U20__audit-013** [major, conf 97, L1] `PhysProof/Foundations/TrianglePattern.lean:152-157 (@[simp] def commonRole + @[simp] theorem rh` · **confirmed** / novel / fix_ok  
  `@[simp] def commonRole : T.Role := T.ρ₁ T.v₁` and `@[simp] theorem rho1_eq_commonRole : T.ρ₁ T.v₁ = T.commonRole := rfl` are mutually inverse rewrite rules in the DEFAULT simp set  
  ↳ evidence: Probe /tmp/claude-1000/-home-mischa-projects-PhysProof/acb3d66c-5778-40c3-8a24-b89d8a33e7d2/scratchpad/agents/U20/p3.lean, run with `lake env lean`: Lean's own diagnostic fires — 'warning: Possibly lo  
  ↳ fix: Drop `@[simp]` from `def commonRole` (line 152) — the unfolding equation is the wrong normal form here, since the whole point of `commonRole` is to be the canonical targe  
  ↳ **verifier:** Fix is correct and minimal (drop `@[simp]` from the def at line 152; keep it on rho1/2/3_eq_commonRole), L1, and I verified no proof in the file depends on the unfolding lemma. Scope correction in the honest direction: the finding says 'every downstream consum
- **U20__audit-014** [major, conf 90, L3] `PhysProof/Foundations/TrianglePattern.lean:402-409 theorem triangleFamily_sameRole_commonRole_h` · **confirmed** / partially / fix_ok  
  The s573 honesty correction replaced a vacuous `∃ σ, True` sorry with a theorem that has no TriangleFamily content of its own: its body is `ht₁.trans ht₂.symm`, i.e. a direct insta  
  ↳ evidence: Lines 402-409 verbatim: `theorem triangleFamily_sameRole_commonRole_heq (R : Type u₄) (target : R) (T₁ T₂ : TriangleFamily) (_hR₁ : T₁.Role = R) (_hR₂ : T₂.Role = R) (ht₁ : HEq T₁.commonRole target) (  
  ↳ fix: Two options that both preserve strength. (a) Make the unused hypotheses load-bearing by stating the transported, homogeneous version — `theorem triangleFamily_sameRole_co  
  ↳ **verifier:** Fix is correct and both options preserve strength; option (b) `triangleFamily_commonRole_determined` is the better one -- it is genuinely about this structure and is ~6 LOC via all_projections_eq_commonRole. Autonomy correction: both options are L3, not L1 -- 
- **U20__audit-019** [major, conf 94, L3] `PhysProof/Foundations/PhysicalConstants.lean:200-217 class NaturalUnits / class PlanckUnits` · **confirmed** / novel / fix_ok  
  `NaturalUnits` and `PlanckUnits` are classes whose every field is DEFINITIONALLY TRUE, so they are trivially inhabited and can never fail. `PhysConst.hbar := Quantity.ofReal action  
  ↳ evidence: Probe /tmp/claude-1000/-home-mischa-projects-PhysProof/acb3d66c-5778-40c3-8a24-b89d8a33e7d2/scratchpad/agents/U20/p5.lean, clean run (no errors): `example : PhysConst.hbar.val = 1 := rfl`, `example :   
  ↳ fix: Make the classes discriminating by parameterising the constants rather than hard-setting them: `class UnitSystem where hbarVal cVal GVal : ℝ; hbar_pos : 0 < hbarVal; …` w  
  ↳ **verifier:** Fix is correct and is the textbook application of the s895 lesson (a definition's NAME asserts structure the build never checks; state it as a predicate, prove it, then mutate the control). Sequencing correction: put the 'minimum honest alternative' FIRST -- t
- **U20__audit-024** [major, conf 97, L1] `PhysProof/Foundations/Units.lean:96-99 (REFERENCES) and 106-107 (NARRATIVE), plus the dashboard` · **confirmed** / partially / fix_ok  
  The arXiv:2509.13142 citation is MIS-ATTRIBUTED: the file credits it to 'Novak & Escardio 2023'. The paper at that identifier is 'Formalizing dimensional analysis using the Lean th  
  ↳ evidence: Line 94-99 REFERENCES: 'PAPER: Novak & Escardio 2023 / url: https://arxiv.org/abs/2509.13142 / note: UNVERIFIED citation (s797 scrub) — the auto-enrichment had grafted an RSV-vaccine abstract and a bo  
  ↳ fix: Correct both blocks to 'Bobbin, Jones, Velkey & Josephson (2025), "Formalizing dimensional analysis using the Lean theorem prover", arXiv:2509.13142' and drop the UNVERIF  
  ↳ **verifier:** Fix is correct: attribute to Bobbin, Jones, Velkey & Josephson (2025) and drop the UNVERIFIED note, L1 across REFERENCES, NARRATIVE and the dashboard links block. The stated general rule -- an UNVERIFIED note in one block does not license an uncaveated citatio
- **U20__audit-026** [major, conf 95, L2] `PhysProof/Foundations/Units.lean:376-500 (structure Quantity and all its operations)` · **confirmed** / novel / fix_needs_change  
  The typed `Quantity` system — the object the s739 hardening was FOR, and the object every 'type-safe units' claim in this unit rests on — has ZERO consumers outside its own two fil  
  ↳ evidence: `grep -rn '\bQuantity\b' --include='*.lean' PhysProof/ | grep -v 'Foundations/Units.lean\|Foundations/PhysicalConstants.lean'` → EMPTY. `grep -rl 'Dimension\.\(dimensionless\|energy\|mass_\|area\)' --  
  ↳ fix: Wire ONE real consumer, which also settles the truth of the dashboard claim. Smallest credible target: give `Validation/Measurement.lean`'s record a `Quantity`-typed `val  
  ↳ **verifier:** Fix needs change on the wiring half, which the finding states too easily: `Measurement.value : Q` while `Quantity.val : R`, so a `toQuantity : (m : Measurement) -> Quantity m.dimension` accessor is not an index-only change -- it crosses Q -> R and would have t

### U21__audit — 28 findings (2 critical, 8 major, 14 minor, 4 enhancement)

- **U21__audit-018** [critical, conf 97, L3] `PhysProof/Foundations/Probability/BornRuleFromBits.lean:297-311 EnvariancePrinciple` · **confirmed** / partially / fix_ok  
  `def EnvariancePrinciple (n : ℕ) (amplitudes : Fin n → ℂ) : Prop` is FALSE for any amplitude family that is not equal-modulus, and its docstring asserts it as Zurek's derivation ('  
  ↳ evidence: Kernel-checked refutation, typechecks clean at /tmp/.../scratchpad/agents/U21/p5.lean: `theorem envariance_false : ¬ EnvariancePrinciple 2 ![(1 : ℂ), 2]`, witnessed by `prob := ![(1:ℝ), 0]` (nonneg, s  
  ↳ fix: L3 (statement change on a published def). Two honest routes. (a) Fix the statement: add the missing Zurek hypothesis -- envariance constrains prob through the SWAP symmet  
  ↳ **verifier:** PhysProof/Foundations/Probability/BornRuleFromBits.lean:297-311 `def EnvariancePrinciple (n : ℕ) (amplitudes : Fin n → ℂ) : Prop` is FALSE as stated, kernel-refuted at n=2, amplitudes = ![1,2], prob = ![1,0] (probe reproduces in ~30 LOC, pure kernel). Its only
- **U21__audit-022** [critical, conf 95, L3] `PhysProof/Foundations/Probability/MartinLofRandomness.lean:621-628 EffectiveMLTest (codeBound_s` · **confirmed** / novel / fix_needs_change  
  The module's own correction to the vacuity it discovered in s130 is itself degenerate: for ANY universal interpreter, EVERY sequence is `EffectiveMLRandom`. `codeBound_spec` demand  
  ↳ evidence: Kernel-checked, typechecks clean at /tmp/.../scratchpad/agents/U21/p6.lean: `theorem effectiveMLRandom_trivial (U : UniversalInterpreter) (hU : U.IsUniversal) (s : InfSequence) : EffectiveMLRandom U s  
  ↳ fix: L3 (structure field statement change on a published notion). The standard theory bounds the complexity of the TEST INDEX, not of the strings: a c.e. test is described by   
  ↳ **verifier:** PhysProof/Foundations/Probability/MartinLofRandomness.lean:621-628 `EffectiveMLTest.codeBound_spec` is degenerate: at ANY universal interpreter EVERY sequence is `EffectiveMLRandom` (:635-637), kernel-verified in ~15 LOC from the file's own `effective_test_fai
- **U21__audit-001** [major, conf 97, L1] `PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean:9 (@dashboard relevance), :40 (` · **confirmed** / partially / fix_ok  
  The s646/s787 correction to `K_hasGap_bounded`'s own docstring (which states plainly that the prose 'K(hasGap) at most 95' was FALSE since s646 — the flat serialization is 102 inst  
  ↳ evidence: Probe (lake env lean, scratchpad/agents/U21/p1.lean): `#eval gapDetectorUnaryAST.length` = 29, `#eval gapDetectorUnaryStr.length` = 102, `#eval gapDetectorLength` = 29. Uncorrected sites: line 9 `rele  
  ↳ fix: Docstring/metadata only (no statement change): rewrite the five sites to say what is true -- `gapDetectorLength = gapDetectorUnaryAST.length = 29` counts TOP-LEVEL AST no  
  ↳ **verifier:** Six uncorrected sites in PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean assert the s646-refuted '95 characters' claim: :9 (@dashboard relevance -- published to the live dashboard), :39, :45, :47, :54, :431/:433/:445 (Bridge-5 docstring + inlin
- **U21__audit-002** [major, conf 90, L1] `PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean:291 K_auxInterp_one / :306-333 ` · **partially** / already_handled / fix_ok  
  `K_not_computable`'s two-witness refutation rests on the junk-value branch of `kolmogorovComplexity`, not on a genuine complexity difference: K_auxInterp([1]) = 0 only because NO p  
  ↳ evidence: Line 285-296: `private noncomputable def auxInterp : eval := fun p => if p = 1 then some [0] else none`, and `K_auxInterp_one : kolmogorovComplexity auxInterp [1] = 0 := by unfold; split; · exfalso ..  
  ↳ fix: Strengthen, preserving the statement verbatim (~25 LOC, L1): replace `auxInterp` with `auxInterp2 : eval := fun p => if p = 1 then some [0] else if p = 2 then some [1] el  
  ↳ **verifier:** Downgrade to 'enhancement' (severity), category 'proof-robustness'. K_not_computable (KolmogorovComplexity.lean:320) is CORRECT and its junk-branch dependence is already disclosed twice in the same file (:290, :378). The improvement stands and is worth doing: 
- **U21__audit-006** [major, conf 94, L3] `PhysProof/Foundations/AlgorithmicInfo/AlgorithmicProbability.lean:349-360 solomonoffPrior (docs` · **confirmed** / novel / fix_ok  
  `solomonoffPrior` sums over ALL p : ℕ, never over `U.programs`, so the entire Part I apparatus (`KraftInequalityHolds`, `PrefixFreeSet.programs`, `PrefixFreeSet.kraft_inequality`)   
  ↳ evidence: Definition (line 358-359): `∑' (p : ℕ), if U.eval p = some x then (2:ℝ) ^ (-(U.length p : ℤ)) else 0` -- `U.programs` does not occur, and `U.eval`'s domain is unrestricted ℕ. Countermodel, kernel-chec  
  ↳ fix: L3 (statement change on a def, so route via a proposal): restrict the prior's index to the declared program set -- `∑' (p : U.programs), if U.eval p.val = some x then (2:  
  ↳ **verifier:** As filed. Two distinct sub-defects to fix separately: (i) the structural decoupling -- PrefixFreeSet.programs / kraft_inequality are inert with respect to solomonoffPrior, so the entire Part I apparatus (including the s394 KraftInequalityHolds.placeholder_unco
- **U21__audit-007** [major, conf 92, L1] `PhysProof/Foundations/AlgorithmicInfo/AlgorithmicProbability.lean:99-125 (REFERENCES); Kolmogor` · **confirmed** / partially / fix_ok  
  The auto-enriched REFERENCES blocks carry DOI / arXiv / abstract / cited_by metadata belonging to DIFFERENT papers than the records they annotate. In several records the `doi:` fie  
  ↳ evidence: AlgorithmicProbability.lean:100-102 `PAPER: Solomonoff 1964 / url: https://doi.org/10.1016/S0019-9958(64)90131-7 / doi: 10.3390/a30302555` (Elsevier url vs an MDPI-prefix DOI with a nonsense suffix).   
  ↳ fix: L1: strip every `doi:`/`arxiv:`/`abstract:`/`cited_by:`/`open_access:` field whose publisher prefix disagrees with the record's own `url:`, leaving the hand-written `url:  
  ↳ **verifier:** As filed. Escalate the L2 half: this is a REPEAT of a 2026-08-06 audit finding that was recorded and never acted on, and the pollution is mirrored into .references-db (machine-readable, consumed by tooling), so the lint should be a gate, not a report. Scope ch
- **U21__audit-008** [major, conf 97, L1] `PhysProof/Foundations/Holography/AreaTheorem.lean:10 (@dashboard relevance), :75 (module header` · **confirmed** / novel / fix_needs_change  
  The module's headline empirical citation -- the first observational test of the area theorem -- is wrong in volume, page, year AND author list, in four places including the publish  
  ↳ evidence: WebFetch of https://arxiv.org/abs/2012.04486 (the arXiv id the module's own `links:` block already lists correctly): Title 'Testing the black-hole area law with GW150914'; Authors Maximiliano Isi, Wil  
  ↳ fix: L1 metadata edit at all five sites: 'Isi, M., Farr, W. M., Giesler, M., Scheel, M. A. & Teukolsky, S. A. (2021). Testing the black-hole area law with GW150914. Phys. Rev.  
  ↳ **verifier:** Correct citation: Isi, M., Farr, W. M., Giesler, M., Scheel, M. A. & Teukolsky, S. A. (2021). 'Testing the black-hole area law with GW150914.' Phys. Rev. Lett. 127, 011103. doi:10.1103/PhysRevLett.127.011103, arXiv:2012.04486. Full site list to fix: PhysProof/
- **U21__audit-009** [major, conf 95, L3] `PhysProof/Foundations/Holography/AreaTheorem.lean:228-236 HawkingAreaWitness` · **confirmed** / novel / fix_ok  
  `structure HawkingAreaWitness` -- docstring '**Hawking area theorem witness structure** ... exposing the area-theorem content at the Lean type level' -- carries three bare `Measure  
  ↳ evidence: Lines 234-236: `initial_primary : Measurement / initial_secondary : Measurement / final : Measurement` -- no proof field. Kernel-checked countermodel in scratchpad/agents/U21/p3.lean (typechecks clean  
  ↳ fix: L3 (structure signature change): add a fourth field `area_theorem : (final.value : ℝ) ^ 2 > (initial_primary.value : ℝ) ^ 2 + (initial_secondary.value : ℝ) ^ 2` and popul  
  ↳ **verifier:** Downgrade severity major -> minor (the docstring self-locates the content in the companion theorem). The proposed L3 fix is correct and is a genuine strengthening in the Core-Principle-5 sense: adding `area_theorem : (final.value : R)^2 > (initial_primary.valu
- **U21__audit-012** [major, conf 96, L1] `PhysProof/Foundations/Holography/AreaTheoremGW250114.lean:97-100 (NARRATIVE block)` · **confirmed** / novel / fix_needs_change  
  The NARRATIVE reports the two GW250114 area Measurements as '240,000 +- 12,000 km²' and '400,000 +- 20,000 km²'. Those are the RETIRED +-5% figures that session 647 explicitly iden  
  ↳ evidence: PhysProof/Validation/CosmologyGravity/GravitationalWaveTest.lean:327 `uncertainty := 24000 -- ± 10%: conservative encoding of the LVK paper's "< 10%" credible interval (the paper reports no tighter pu  
  ↳ fix: L1: change the NARRATIVE to '(240,000 +- 24,000 km²)' and '(400,000 +- 40,000 km²)', and carry over the s647 provenance sentence so the +-10% is visibly a conservative en  
  ↳ **verifier:** As filed, plus: the same +-12,000 / +-20,000 text is stored in .references-db:5079 under the module's 'narrative' key and must be re-synced in the same pass. I checked Papers/modules/PhysProof_Foundations_Holography_AreaTheoremGW250114.html and .papers-db and 
- **U21__audit-015** [major, conf 93, L2] `PhysProof/Foundations/Holography/BekensteinBousso.lean:445-467 face_bekenstein_saturation_dynam` · **confirmed** / novel / fix_needs_change  
  The three non-trivial 'faces' of the Tetrahedron are built by reusing `BekensteinBoussoTriangle` and stuffing measurements into fields whose NAMES then lie about them: face 2's `bo  
  ↳ evidence: Kernel-checked in scratchpad/agents/U21/p4.lean (all rfl, typecheck clean): `face_bekenstein_bousso_dynamic.saturation_side.dimension = Dimension.mass_`; `face_saturation_bousso_dynamic.bekenstein_sid  
  ↳ fix: L2: give the faces their own type rather than reusing the semantic one. Either (a) `structure HolographicFace where v1 v2 v3 : Measurement` with role-neutral field names,  
  ↳ **verifier:** Downgrade major -> minor (dead defs, positionally disclosed, no falsified theorem). Keep the finder's option (a) -- a role-neutral `HolographicFace` type with v1/v2/v3, the canonical static triangle keeping its semantic type -- and DROP the L4 deletion alterna

### U22__audit — 21 findings (2 major, 15 minor, 4 enhancement)

- **U22__audit-002** [major, conf 92, L1] `PhysProof/Foundations/Awareness/Sun.lean:48-51 (PLAIN block)` · **partially** / novel / fix_ok  
  The Plain-Language Gloss describes a claim this module does not make and that contradicts its headline theorem. PLAIN: 'how much computing would it take to simulate every atom of t  
  ↳ evidence: sed -n 48,51p PhysProof/Foundations/Awareness/Sun.lean (gloss text) vs sed -n 205,211p (theorem conjoins sun_landauer_rate_exceeds_biosphere, sun_bekenstein_capacity_exceeds_biosphere). grep -n 'falls  
  ↳ fix: Rewrite the PLAIN block to gloss THIS module: the Sun as a candidate on the four-item checklist — it passes the 'fridge is hot' item overwhelmingly (5772 K; capacity dwar  
  ↳ **verifier:** Severity minor (not major): the PLAIN block at Sun.lean:48-51 glosses GaiaSimulation.lean's thesis rather than this module's, and never states what Sun.lean proves; it does not contradict sun_satisfies_capacity_not_organization, because the two speak of differ
- **U22__audit-007** [major, conf 97, L1] `PhysProof/Foundations/Awareness/Empirical.lean:9,12,16,28,183,206 (and neighbour PhysProof/Vali` · **confirmed** / novel / fix_ok  
  Six sites attribute the hydrogen 1S-2S measurement used by rydberg_relative_agreement to 'Parthey et al., PRL 107, 203001 (2011)' (including a dashboard link to that DOI). The valu  
  ↳ evidence: grep -n Parthey PhysProof/Foundations/Awareness/Empirical.lean -> 9,12,16,28,183,206. sed -n 214,226p PhysProof/Validation/ParticlePhysics/SpectralTest.lean -> source := 'Matveev et al., Phys. Rev. Le  
  ↳ fix: Replace 'Parthey 2011 / PRL 107, 203001 / doi 10.1103/PhysRevLett.107.203001' with 'Matveev et al. 2013 / PRL 110, 230801 / doi 10.1103/PhysRevLett.110.230801' at all six  
  ↳ **verifier:** Seven sites in Empirical.lean (9, 12, 16, 28, 51, 183, 206) plus AwarenessTest.lean:254 -- and SpectralTest.lean still carries five more (see U60__audit-003), so fix all three files in one sweep. Severity major is defensible over the sibling unit's 'minor' bec

### U23__audit — 23 findings (2 major, 14 minor, 7 enhancement)

- **U23__audit-009** [major, conf 95, L3] `PhysProof/Foundations/Cognition/AwarenessBridge.lean:334-343 precisionBits_finite` · **confirmed** / novel / fix_ok  
  theorem precisionBits_finite (net : Finset X) : ∃ b : ℝ, precisionBits net = b is a tautology — every real-valued term equals some real (⟨_, rfl⟩). The docstring sells it as 'The b  
  ↳ evidence: Probe agents/U23/p2.lean (C): example (x : ℝ) : ∃ b : ℝ, x = b := ⟨x, rfl⟩ compiles — the theorem is this schema instantiated. grep precisionBits .inhabitation-only.json → absent. The theorem is ungua  
  ↳ fix: L3: replace with a content-bearing statement, e.g. (a) precisionBits_nonneg_of_nonempty : 0 < net.card → 0 ≤ precisionBits net, and (b) the actual connection the docstrin  
  ↳ **verifier:** Confirmed as a genuine Principle-5 vacuity that all six honest-count detectors miss. Two additions to the fix. (1) The module docstring at AwarenessBridge.lean:191-196 lists this declaration under the heading '## The theorem (genuine)' -- that heading and the 
- **U23__audit-010** [major, conf 90, L2] `PhysProof/Foundations/Cognition/AwarenessBridge.lean:160 (import PhysProof.Foundations.Awarenes` · **confirmed** / novel / fix_needs_change  
  The module is named AwarenessBridge, its dashboard header lists blockedBy: awareness_core and says 'the one theorem that closes the gap', yet NO declaration from Foundations/Awaren  
  ↳ evidence: grep -n 'AlphabetizationClosure\|ThermodynamicGrounding\|HonestlyClassifies\|EmpiricallyAnchored\|IsAware' AwarenessBridge.lean → single hit, line 157, inside the REFERENCES comment string. All 12 top  
  ↳ fix: Either (L1) state the actual bridge: e.g. theorem a2_entry_point (S : PhysicalAwareSystem) (hT : ThermodynamicGrounding S) (hK : IsCompact stateSpace) (hε : 0 < ε) : ∃ ne  
  ↳ **verifier:** Confirmed; the AUTONOMY labels on both branches are wrong and the branches should be reordered. (1) Branch one is labelled L1 but proposes a NEW public cross-module theorem `a2_entry_point` taking `ThermodynamicGrounding S` -- new public API spanning Awareness

### U24__audit — 18 findings (4 critical, 4 major, 7 minor, 3 enhancement)

- **U24__audit-001** [critical, conf 97, L3] `PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean:804 bisectLimit_is_eigenvalue_a` · **confirmed** / partially / fix_needs_change  
  The private axiom `bisectLimit_is_eigenvalue_axiom` (and hence the public theorem `bisectLimit_is_eigenvalue`) is FALSE: at the file's own s802 countermodel `sturmCounterexampleMat  
  ↳ evidence: Probe /tmp/.../agents/U24/probe1.lean (#eval, oleans fresh): eigLowerBound/eigUpperBound = (-4, 4); countEigsBelow A3 t for t = -3,-5/2,-2,-3/2,-1,-1/2,0,2,3 = 0,0,0,2,1,2,2,2,3 (0 at t=-2 and 1 at t=  
  ↳ fix: (L3) Do NOT keep the axiom: either (a) delete `bisectLimit_is_eigenvalue_axiom` and restate `bisectLimit_is_eigenvalue` with a `sorry` body and the hypothesis that no lea  
  ↳ **verifier:** Severity critical is right, and the claim should be upgraded: it is not 'the evaluation now settles it' but 'the evaluation settles what META/citation-audit-s801-A.md already argued in s801 and s802 declined to close'. FIX MUST CHANGE: option (a) 'restate bise
- **U24__audit-002** [critical, conf 96, L3] `PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean:841 bisectNth_converges_to_ith_` · **confirmed** / partially / fix_needs_change  
  The private axiom `bisectNth_converges_to_ith_axiom` is FALSE at the same countermodel with i = 0: the bisection for the smallest eigenvalue converges to -2 (the SECOND-smallest ei  
  ↳ evidence: probe1.lean #eval: eigApprox H3 _ 0 k = -15/8,-31/16,-63/32,...,-255/128 -> -2; bisectInterval A3 0 (-4) 4 s = (-4,4),(-4,0),(-2,0),(-2,-1),(-2,-3/2),... (lower end pinned at -2 because countEigsBelow  
  ↳ fix: (L3) Same treatment as -001: delete the axiom, keep the theorem statement with `sorry` (or add the non-vanishing-minors hypothesis), add a kernel refutation (needs sqrt5   
  ↳ **verifier:** Same correction as -001: no sorry body on a kernel-refuted statement. Also note the i=0 route the claim narrates is NOT the route the landed refutation takes -- the kernel proof goes through i=1 and needs no sqrt5-in-spectrum lemma for the bisectLimit half (it
- **U24__audit-003** [critical, conf 99, L3] `PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean:804 bisectLimit_is_eigenvalue_a` · **confirmed** / novel / fix_needs_change  
  KERNEL-CHECKED: `False` is derivable in the live environment from `bisectLimit_is_eigenvalue` alone. The probe proves `theorem bisectLimit_is_eigenvalue_refuted : False` whose `#pr  
  ↳ evidence: Probe file copied to /tmp/.../findings/U24__audit-003-bisectLimit_refutation.lean (135 lines; imports only PhysProof.Foundations.ComputableAnalysis.FiniteDimSpectral). Run: lake env lean <file>; outpu  
  ↳ fix: (L3, ~140 LOC, all written) Land the probe's lemmas in FiniteDimSpectral.lean next to the s802 section as the promised 'kernel-refuting' step (the file's own docstring na  
  ↳ **verifier:** Highest-value item in the unit; confidence 99 is justified. FIX CORRECTION: 'restate the wrappers as sorry'd theorems' must go -- see -001. The rest of the fix is right, including the private-name wrinkle (the axiom is `private`, so the refutation must live in
- **U24__audit-011** [critical, conf 99, L3] `PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean:841 bisectNth_converges_to_ith_` · **confirmed** / novel / fix_needs_change  
  KERNEL-CHECKED (companion to -002/-003): `False` is derivable from `bisectNth_converges_to_ith` alone. With the TRUE sorted spectrum e3 = ![-sqrt5, -2, sqrt5] of the s802 countermo  
  ↳ evidence: Probe /tmp/.../findings/U24__audit-011-both_bisection_axioms_refuted.lean (single file, imports only FiniteDimSpectral). `lake env lean` output: 'bisectLimit_is_eigenvalue_refuted' depends on axioms:   
  ↳ fix: (L3) Same as -003: land both refutation theorems in FiniteDimSpectral.lean, register both axioms in `.refuted-axioms.json` (refuted_session = the landing session, refutat  
  ↳ **verifier:** Confirmed at full strength. Same fix correction as -003 (no sorry on a refuted statement). Worth adding to the finding: with both axioms refuted, every declaration whose kernel closure contains them is warrant-empty per scripts/detect-warrant-empty.py -- .axio
- **U24__audit-004** [major, conf 92, L2] `PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean:138 signChanges / :152 countEig` · **confirmed** / partially / fix_ok  
  Root cause of -001/-002: `signChanges` treats a zero minor followed by a nonzero as ONE change and a zero followed by zero as none, so at thresholds where a leading minor vanishes   
  ↳ evidence: probe1.lean: countEigsBelow A3 at -2 -> 0, at -3/2 -> 2, at -1 -> 1, at -1/2 -> 2 (non-monotone in t); the file's own `countEigsBelow_not_monotone` (kernel) at :731. Classical fix: Jacobi/Sylvester co  
  ↳ fix: (L2, ~250-400 LOC) Replace `countEigsBelow` by a provably-correct counter: compute the characteristic polynomial (Matrix.charpoly over Q is computable via `Matrix.charpol  
  ↳ **verifier:** Downgrade the novelty framing (the root cause was named in s801 and kernel-witnessed in s802); keep the severity. The fix is sound and charter-consistent (in-house Sturm / LDL^T inertia, not a Mathlib wait). One technical note on the 'perturb the threshold' va
- **U24__audit-012** [major, conf 93, L3] `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:5941 neural_extends_bf_gap_de` · **confirmed** / novel / fix_ok  
  `neural_extends_bf_gap_detector` is listed in the module header as 'continuous extension of BF detector' and in .sorry-db as done/genuine, but its statement approximates the PLACEH  
  ↳ evidence: sed -n 5926,5958p NeuralApproximation.lean: target `(fun _x => fun _i => (0 : R))`, proof `refine ⟨⟨1, 0, 0, 0, 0, ε, hε, ?_⟩, le_refl ε⟩; ... simp [reluMLP, relu]; linarith`; .sorry-db record {name:   
  ↳ fix: (L3) Either delete the stub and point the header at `neural_extends_bf_gap_detection_unconditional`, or restate it with the real target (`spectralGapMatrix` composed with  
  ↳ **verifier:** Confirmed; major is defensible because the record counts. Fix is right and L3 is the correct level. Two notes for the fix: (i) the in-source NOTE at :5951-5953 DOES disclose the placeholder, which is precisely why bucket C of .inhabitation-only.json ('the witn
- **U24__audit-013** [major, conf 95, L3] `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:5968 neural_output_computable` · **confirmed** / novel / fix_needs_change  
  The 'Connection to ItFromBit' theorem has conclusion `∃ (y : Fin k → Q), y = <closed expression>` and proof `⟨_, rfl⟩` -- the same `∃ lam, lam = X` shape that FiniteDimSpectral.lea  
  ↳ evidence: sed -n 5960,5983p NeuralApproximation.lean; proof body `exact ⟨fun i => ..., rfl⟩`; compare the s394 note at FiniteDimSpectral.lean:1043-1046 ('The pre-394 conclusion ∃ lam, lam = X ... was VACUOUS --  
  ↳ fix: (L3, ~25 LOC) Replace with a computable `def reluMLPRat (W₁ b₁ W₂ b₂ x) : Fin k → Q` and the genuine bridge theorem `reluMLP (W₁.map Rat.cast) (fun j => b₁ j) (W₂.map Rat  
  ↳ **verifier:** Confirmed, but two corrections. (1) SEVERITY slightly inflated: the theorem has NO .sorry-db record at all, so it does not enter the published Done count -- it is a vacuous public theorem with a content-claiming docstring, not a count inflation. (2) The fix's 
- **U24__audit-015** [major, conf 90, L2] `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:715 coordPolynomialFunction_u` · **partially** / novel / fix_ok  
  The headline route does not use the ~4500 LOC of Yarotsky machinery. `coordPolynomialFunction_uniform_relu_approximable` DISCARDS its polynomial hypothesis `_hg` and approximates e  
  ↳ evidence: sed -n 715,770p (proof: `obtain ... := multivariate_continuous_to_shallow_relu_uat_axiom n f_last hf_last K hK ε hε`, comment 'The hypothesis _hg ... is unused at this composition level'); grep -rl fo  
  ↳ fix: (L2) Two honest options: (1) Reconnect: define `DeepReluMLP` (list of layers), prove `yarotskyDeepMLP`/`multiplyViaYarotskyDeep` are instances, prove `coordPolynomialFunc  
  ↳ **verifier:** Rewrite claim (b) as 'the Yarotsky branch is terminal -- coordPolynomialFunction_value_level_approximable has zero consumers, so Phases C-E feed nothing', not 'each of these names has zero consumers'. The rest stands and major is right. Fix is charter-consiste

### U25__audit — 15 findings (7 major, 4 minor, 4 enhancement)

- **U25__audit-001** [major, conf 97, L1] `PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean:1638-1649 (docstring of `spect` · **confirmed** / novel / fix_ok  
  The docstring asserts a demonstrably false fact about Lean's axiom accounting: "The downstream consumer benefits whenever `n` is fixed at a concrete `<= 4` value -- the kernel reso  
  ↳ evidence: Probe /tmp/claude-1000/-home-mischa-projects-PhysProof/acb3d66c-5778-40c3-8a24-b89d8a33e7d2/scratchpad/agents/U25/p1.lean (run with `lake env lean`):
  theorem specialised_at_3 : Continuous (fun p : {  
  ↳ fix: L1 docstring correction. Replace the '#print axioms on the specialised consumer sees only [...]' sentence with the true statement: 'the axiom stays in this constant's clo  
  ↳ **verifier:** Same defect, two extra mirror sites the finder missed: lines 1660-1661 (`continuous_gapExtendedScalar_unconditional`) and 1669-1670 (`continuous_gapExtended_unconditional`) both carry the compressed form of the same false promise, '**Pure-kernel** for `n <= 4`
- **U25__audit-002** [major, conf 96, L1] `PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean:60 (module NARRATIVE block)` · **confirmed** / novel / fix_needs_change  
  The NARRATIVE says the local axiom `hermitian_eigenvalues0_continuous` is 'now structurally redundant for n <= 4 (those branches are pure-kernel) and live only in the n >= 5 fallba  
  ↳ evidence: grep -n 'hermitian_eigenvalues0_continuous n' NeuralGapDetection.lean -> lines 1495 (continuous_gapExtendedScalar) and 1515 (continuous_gapExtended), both inside `by_cases hn : 2 <= n` positive branch  
  ↳ fix: L1 narrative correction plus an L1 proof edit: (a) rewrite the NARRATIVE sentence to say the axiom is live in `continuous_gapExtended`, `continuous_gapExtendedScalar`, th  
  ↳ **verifier:** Keep the claim; drop fix part (b) or relabel it as cosmetic. The honest narrative sentence: 'the axiom is live in seven declarations — continuous_gapExtended, continuous_gapExtendedScalar, their two _unconditional companions, spectralGapMatrix_continuous_uncon
- **U25__audit-003** [major, conf 93, L1] `PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean:902 `hermitian_middle_eigenval` · **confirmed** / novel / fix_needs_change  
  The name and docstring promise a fact about the middle eigenvalue band that the STATEMENT does not carry. The docstring says 'for any n >= 2, the SUM of the middle band of eigenval  
  ↳ evidence: sed -n '890,915p' NeuralGapDetection.lean shows the full statement:
  theorem hermitian_middle_eigenvalues_sum_continuous {n : N} (_hn : 2 <= n) :
    Continuous (fun (p : { H : Matrix (Fin n) (Fin n)  
  ↳ fix: L1: add the missing equality as a companion lemma and strengthen the statement to a conjunction (never weaken): `theorem hermitian_middle_eigenvalues_sum_eq {n} (hn : 2 <  
  ↳ **verifier:** Severity minor. Autonomy: L1 for the new `hermitian_middle_eigenvalues_sum_eq` companion only; L3 for strengthening the conclusion of `hermitian_middle_eigenvalues_sum_continuous` to the conjunction, L2 for the rename fallback. Preferred (L1-only) route: add t
- **U25__audit-006** [major, conf 92, L3] `PhysProof/Foundations/ComputableAnalysis/PredictionEquivalence.lean:187 `physical_predictions_a` · **confirmed** / partially / fix_needs_change  
  The headline 'every physical prediction is computable' theorem carries no information about the Hamiltonian. Its conclusion is `exists gap n, gap = pred.hamiltonian.computableSpect  
  ↳ evidence: Probe /tmp/claude-1000/.../agents/U25/p2.lean compiles clean and proves both:
  theorem content_is_archimedean (x : ComputableReal) (prec : Q) (hp : 0 < prec) : exists n, |x.toReal - (x.approx n : R)|  
  ↳ fix: L3 (statement/taxonomy). Do not weaken anything: (a) correct the docstrings and the s205/s207 comment blocks to say explicitly that the bound relates `gap` to its own lim  
  ↳ **verifier:** Keep the claim and fix parts (a) docstring/comment correction and (b) the `_unconditional`-style sorry companion tagged with the FiniteDimSpectral blocker. DROP part (c): leave .sorry-db proof_kind 'genuine' — the theorem is a genuine proof of what it states; 
- **U25__audit-007** [major, conf 94, L3] `PhysProof/Foundations/ComputableAnalysis/PredictionEquivalence.lean:237 `digital_physics_predic` · **confirmed** / novel / fix_ok  
  The docstring says 'This theorem proves step 3: any prediction computation has a strictly positive energy cost bounded below by Landauer's principle.' The statement proves nothing   
  ↳ evidence: sed -n '236,247p' PredictionEquivalence.lean: statement + `exact <1, one_pos, 1, one_pos, landauerBound_pos 1 one_pos 1 one_pos>`.
Line 400 of the same file: `(forall (steps : N) (T : R) (hT : 0 < T),  
  ↳ fix: L3 (statement change): restate as `theorem digital_physics_prediction_bootstrap (pred : PhysicalPrediction) (steps : N) (hs : 0 < steps) (T : R) (hT : 0 < T) : 0 < landau  
  ↳ **verifier:** Add to the fix: no in-tree consumer exists (grep across PhysProof/ finds the name only in this file's own module docstring line ~30 and the #check at line ~413), so the statement change is safe; the only companion edits are that module-docstring line and havin
- **U25__audit-010** [major, conf 97, L1] `PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean:1757 `neural_extends_bf_gap_de` · **confirmed** / novel / fix_ok  
  The whole s344-s347 arc (five proved eigenvalue-continuity slices, `spectralGapMatrix_continuous_for_n_le_4`, `continuous_gapExtended_for_n_le_4`) exists to make the Weyl axiom red  
  ↳ evidence: Probe /tmp/claude-1000/.../agents/U25/p3.lean, theorem `neural_extends_for_n_le_4 (n : N) (hn4 : n <= 4) (eps : R) (heps : 0 < eps) (R : R) : exists m W1 b1 W2 b2, forall H hH, (forall i j, |H i j| <=  
  ↳ fix: L1 (new theorem, no existing statement touched): add `neural_extends_bf_gap_detection_for_n_le_4` with the probe's body, plus `assert_no_sorry` and `#print axioms` guards  
  ↳ **verifier:** Severity enhancement (high value). Land it together with 001/002 so the corrected narrative can point at a real pure-Weyl-free export rather than at a promise. Also add `assert_no_sorry` and (per 005's caveat) an `assert_not_axiom`-style pin rather than only a
- **U25__audit-014** [major, conf 95, L1] `PhysProof/Foundations/ComputableAnalysis/PredictionEquivalence.lean:8-9 (@dashboard `desc` and ` · **confirmed** / novel / fix_ok  
  Two claims on the public dashboard surface are false as stated. (a) `relevance` says '... every measurement prediction can be computed to arbitrary precision by a concrete program   
  ↳ evidence: Probe p2.lean: '#print axioms physical_predictions_are_computable' -> [propext, Classical.choice, Quot.sound]; same for it_from_bit_for_predictions, digital_physics_prediction_bootstrap, computable_ph  
  ↳ fix: L1 metadata edit: (a) restate `desc`/`relevance` as 'the computable-approximation pipeline for the spectral gap, with the eigenvalue-agreement step still open (FiniteDimS  
  ↳ **verifier:** Add the sync step the fix omits: the @dashboard block is the source but the live surface is refreshed by the dashboard data sync (Phase E of `make end`), so a metadata-only edit leaves physproof.thisness.us showing the old `relevance` until a sync/deploy runs 

### U26__audit — 19 findings (8 major, 8 minor, 3 enhancement)

- **U26__audit-01** [major, conf 95, L3] `PhysProof/Foundations/ConstructorTheory/Task.lean:233-256 `Task.IsPossible` / `Task.IsImpossibl` · **confirmed** / novel / fix_ok  
  Possibility in this constructor theory is purely set-theoretic: `T.IsPossible ↔ (T.input = ∅ ∨ T.output.Nonempty)` and `T.IsImpossible ↔ (T.input.Nonempty ∧ T.output = ∅)`. No law   
  ↳ evidence: Probe theorems `isPossible_iff` and `isImpossible_iff` in /tmp/claude-1000/-home-mischa-projects-PhysProof/acb3d66c-5778-40c3-8a24-b89d8a33e7d2/scratchpad/agents/U26/probe1.lean (compiles clean under   
  ↳ fix: L1 now: add `Task.isPossible_iff` / `Task.isImpossible_iff` to Task.lean as an honest disclosure lemma pair and say in the `Task.IsPossible` docstring that the current mo  
  ↳ **verifier:** Severity should be moderate, not major: nothing here is false, no Lean type signature is weakened, and the load-bearing bridge (`spectralSupport_no_gap` -> `hasMassGap_implies_vacuumExcitation_impossible`, pure kernel per my `#print axioms`) does real spectral
- **U26__audit-02** [major, conf 92, L1] `PhysProof/Foundations/ConstructorTheory/ImpossibilityTriangle.lean:69-77 module header 'Structu` · **confirmed** / partially / fix_needs_change  
  The file claims the three sides 'are all instances of `Task.IsImpossible`'. This is false for two of the three: (i) the no-cloning witness `quantum_no_cloning_from_constructors` is  
  ↳ evidence: Probe /tmp/claude-1000/-home-mischa-projects-PhysProof/acb3d66c-5778-40c3-8a24-b89d8a33e7d2/scratchpad/agents/U26/probe1.lean (compiles clean under `lake env lean`): `def cloningTask (S) (blank : S) :  
  ↳ fix: L1: correct the header/docstrings — the shared role is the enum `FundamentalImpossibility`, not `Task.IsImpossible`; state explicitly that one side has a non-Task witness  
  ↳ **verifier:** The no-cloning content ALREADY EXISTS in this repository, sorry-free: `no_perfect_cloning_tensor` at PhysProof/Validation/QuantumCloningTest.lean:814 (linearity form on `Quantum.MerminGHZ.vKron`, the genuine Wootters-Zurek kernel), and `no_perfect_cloning_inne
- **U26__audit-03** [major, conf 90, L3] `PhysProof/Foundations/ConstructorTheory/InformationMedium.lean:269-297 `quantum_no_cloning_from` · **confirmed** / already_handled / fix_needs_change  
  The theorem named 'quantum no-cloning' contains no quantum content: its hypothesis says the DIAGONAL map ψ ↦ (ψ,ψ) into the direct sum H ⊕ H preserves inner products, which fails b  
  ↳ evidence: Probe /tmp/claude-1000/-home-mischa-projects-PhysProof/acb3d66c-5778-40c3-8a24-b89d8a33e7d2/scratchpad/agents/U26/probe1.lean (compiles clean under `lake env lean`) theorem `real_no_cloning`: the iden  
  ↳ fix: L3 statement upgrade preserving strength: keep the current theorem (rename to `diagonal_not_isometric` or similar and drop the quantum narration), and add a genuine no-cl  
  ↳ **verifier:** Revised fix, all L1: (1) copy the pass-22 scope note into the `quantum_no_cloning_from_constructors` docstring and cross-reference `no_perfect_cloning_tensor`; (2) correct the file header 'Main definitions' line :43 ('quantum media are NOT fully copyable'); (3
- **U26__audit-04** [major, conf 92, L3] `PhysProof/Foundations/ConstructorTheory/InformationMedium.lean:158-176 `InformationMedium` (fie` · **partially** / partially / fix_ok  
  The structure cannot express the classical/quantum divide its docstring describes ('A substrate satisfying only 1 and 2 is a QUANTUM information medium'). `distinguishable` only as  
  ↳ evidence: Probe /tmp/claude-1000/-home-mischa-projects-PhysProof/acb3d66c-5778-40c3-8a24-b89d8a33e7d2/scratchpad/agents/U26/probe1.lean (compiles clean under `lake env lean`): `noncomputable def quantumMediumAs  
  ↳ fix: L3 statement change (strengthening, no weakening): tie the fields to their arguments — `distinguishable : … → ∃ m : Task S, m.input = A ∪ B ∧ m.output ⊆ (A ×ˢ {tt}) ∪ (B   
  ↳ **verifier:** Correct the claim to: `distinguishable` and `copyable` ignore their attribute arguments; `permutable` uses them but is satisfied by any medium all of whose attributes are nonempty. The proposed L3 field strengthening is the right direction and strictly strengt
- **U26__audit-05** [major, conf 90, L3] `PhysProof/Foundations/ConstructorTheory/InformationMedium.lean:230-234 `information_medium_clas` · **partially** / novel / fix_needs_change  
  Body is the field projection `(classicalMedium S).copyable`; the field is trivially satisfiable (finding 4) and the statement holds for every type S — the `[Fintype S] [DecidableEq  
  ↳ evidence: grep `.sorry-db` for the name → absent; grep `.inhabitation-only.json` for `ConstructorTheory` → 0 hits. Probe: `quantumMediumAsInformationMedium.copyable` gives the same conclusion for S = ℂ with no   
  ↳ fix: L3 taxonomy: register in `.inhabitation-only.json` (constant witness, no failing input) or retire the theorem once finding 4 lands and re-prove it with content (`Fintype`  
  ↳ **verifier:** Severity minor, not major, and the fix must change. Registering it in .inhabitation-only.json would not work: that registry's own preamble scopes it to 'done theorems' drawn from META/mode-b-triage-s858.md Bucket C, and the classifier joins it against .sorry-d
- **U26__audit-07** [major, conf 97, L1] `PhysProof/Foundations/ConstructorTheory/Task.lean:96-109 REFERENCES block` · **confirmed** / novel / fix_ok  
  Two of three PAPER entries carry a DOI that resolves to an unrelated 2022 article, and the third entry carries a machine-grafted Polish-language abstract about a German history mus  
  ↳ evidence: crossref: https://api.crossref.org/works/10.14738/aivp.101.11792 → 'Complimenting the Deep Ideas of Deutsch-Marletto Constructor Theory with the Computational Power of the Pythagorean-Plato Number Sys  
  ↳ fix: L1: replace the two DOIs with 10.1098/rspa.2014.0540 (2015) and none (2025); delete the grafted abstract line. Consider extending `scripts/` citation-graft guard to resol  
  ↳ **verifier:** Confirmed as stated; correct the block range to Task.lean:100-115 (finder said 96-109) and the abstract line to :113. Replacements verified: 2015 -> 10.1098/rspa.2014.0540; 2025 (arXiv:2505.08692) has no Crossref DOI, so remove the line rather than substitute.
- **U26__audit-08** [major, conf 96, L1] `PhysProof/Foundations/ConstructorTheory/InformationMedium.lean:99-120 REFERENCES block` · **confirmed** / novel / fix_ok  
  Three of four entries carry wrong DOIs or mismatched labels: 'Deutsch & Marletto 2015' → doi 10.14738/aivp.101.11792 (an unrelated 2022 image-processing-journal article; URL line i  
  ↳ evidence: crossref lookups: 10.14738/aivp.101.11792 → AIVP 2022 article; 10.1016/s0375-9601(02)00733-8 → Mingsheng Ying, 'Wootters–Zurek quantum-copying machine: the higher-dimensional case', Phys. Lett. A (200  
  ↳ fix: L1: set D&M 2015 doi to 10.1098/rspa.2014.0540; set Wootters–Zurek 1982 doi to 10.1038/299802a0 (already the url); relabel the fourth entry as 'Wootters & Zurek 2009, Phy  
  ↳ **verifier:** Confirmed as stated; block range corrected to InformationMedium.lean:96-116. On the fourth entry, take the RELABEL option rather than deletion: the source is genuine and the entry carries real `cited_by: 101` data that deletion would discard -- relabel to 'Woo
- **U26__audit-09** [major, conf 96, L1] `PhysProof/Foundations/ConstructorTheory/MassGapAsImpossibility.lean:97-101 REFERENCES block, en` · **confirmed** / novel / fix_ok  
  `doi: 10.1142/9789814350198_0018` is attributed to the Clay problem description by Jaffe & Witten; it resolves to V. Gogokhia, 'A possible origin of the Jaffe-Witten mass gap in QC  
  ↳ evidence: crossref: https://api.crossref.org/works/10.1142/9789814350198_0018 → title 'A POSSIBLE ORIGIN OF THE JAFFE-WITTEN MASS GAP IN QCD', author V. Gogokhia, 2011. The Clay description has no DOI (URL http  
  ↳ fix: L1: remove the doi line (keep the Clay URL).  
  ↳ **verifier:** Confirmed as stated (finder's block range :97-101 is one line long; the entry is :97-100, doi at :99). One addition to the fix: the entry's url is https://www.claymath.org/millennium/yang-mills-the-maths-gap/ while the same source is cited as https://www.claym

### U27__audit — 13 findings (4 minor, 9 enhancement)


### U28__audit — 22 findings (6 major, 12 minor, 4 enhancement)

- **U28__audit-01** [major, conf 95, L3] `PhysProof/Foundations/InformationThermodynamics/UltimateLaptop.lean:363 lloyd_coefficient_in_te` · **confirmed** / partially / fix_needs_change  
  Docstring, dashboard desc and NARRATIVE claim the theorem shows 'the Lloyd 2/π coefficient is exactly the value of one of the canonicalTetrahedron measurements' / 'is a face of the  
  ↳ evidence: Probe (scratchpad/agents/U28/probe1.lean) proves `canonicalTetrahedron.speed_limit_side ≠ lloyd_computation_ceiling_coefficient` and that no side has year 2000; sides are landauer_erasure_jun/szilard_  
  ↳ fix: Either (a) rename to `tetrahedron_side_publication_years` and rewrite the three prose sites to say the Lloyd coefficient is the RECIPROCAL of side 3 (not a side), or (b)   
  ↳ **verifier:** Add the missing prose site: UltimateLaptop.lean:11 (diffRationale) 'a connection theorem to the existing canonicalTetrahedron showing the Lloyd 2/π coefficient is one of its sides' repeats the same false claim. Soften one sub-claim: 'side 3 is the MT Measureme
- **U28__audit-02** [major, conf 95, L1] `PhysProof/Foundations/InformationThermodynamics/UltimateLaptop.lean:9 (dashboard desc) and :221` · **confirmed** / novel / fix_ok  
  Dashboard desc: 'proves the Lloyd ceiling is the product (2/π) × m c² / ℏ'. No theorem in the file performs or states that product; ops_per_second_ceiling is a free ℚ literal (5425  
  ↳ evidence: grep '2 m c\|mc²\|/ ℏ' shows only prose; structure fields at 221-237 have no relation between ops_per_second_ceiling and mass_kg (probe: `⟨1, 0, 10^999, 1, _, _⟩ : UltimateLaptop` typechecks). The der  
  ↳ fix: Correct the dashboard desc to 'stores the Lloyd ceiling as a rational literal; the derivation from 2mc²/(πℏ) is kernel-checked in Validation/UltimateLaptopTest.lean (lloy  
  ↳ **verifier:** Add the second site: line 11 (diffRationale) repeats 'proves ... the Lloyd ceiling' framing. One numeric caution for the 'better' half of the fix: lloydCeilingDerived = 5.42557×10⁵⁰ while the Foundations literal is 5.4258×10⁵⁰ — a 2.4×10⁴⁶ gap, which is why th
- **U28__audit-03** [major, conf 90, L1] `PhysProof/Foundations/InformationThermodynamics/ThermoTriangle.lean:296 triangle_numeric_hierar` · **confirmed** / partially / fix_needs_change  
  These theorems order rational literals of physically incommensurable quantities (a heat/kT ln2 ratio tagged Dimension.energy, a fringe visibility, an action coefficient τΔE/ℏ) and   
  ↳ evidence: .dimensional-consistency-report.json flags triangle_numeric_hierarchy 'inhomogeneous-comparison' severity high (landauer_erasure_berut [energy] vs mandelstam_tamm_saturation_coefficient [dimensionless  
  ↳ fix: Keep the arithmetic (true) but rewrite the five docstrings as 'ordering of rational literals with no physical content; the quantities are incommensurable', delete the fal  
  ↳ **verifier:** (a) Over-correction: two of the five docstrings are ALREADY candid — operational_below_mt_theoretical (:430) says outright 'They bound different observables ... so the numeric ordering is *not* a saturation comparison', and page_wootters_ceiling_below_mt_coeff
- **U28__audit-04** [major, conf 85, L3] `PhysProof/Foundations/InformationThermodynamics/GaiaSimulation.lean:798 quantum_exact_cost_open` · **confirmed** / already_handled / fix_needs_change  
  Both permanent sorrys sit on Props that are trivially inhabited (docstrings admit it), so the type carries none of the admitted gap: `∃ m : SimCostModel, m.name ≠ … ∧ m.name ≠ …` a  
  ↳ evidence: Probe: `⟨⟨"x",0,0⟩, by decide, by decide⟩` and `⟨2, by norm_num⟩` close both statements. .sorry-db records both as status permanent / proof_kind permanent (tags honest-open-gap, aware-sun, permanent-b  
  ↳ fix: Do NOT discharge the markers. ADD genuine companions that carry the content: `theorem no_linear_costModel_is_exponential (m : SimCostModel) : ∃ N : ℕ, m.cost N < 2 ^ N` (  
  ↳ **verifier:** The additive half of the fix (genuine companions carrying the real content) is good and is L1 — write them, do not touch the markers. The restatement half is WRONG and must be dropped: putting a `sorry` on a statement the finder himself calls 'now FALSE' makes
- **U28__audit-05** [major, conf 85, L3] `PhysProof/Foundations/InformationThermodynamics/MargolusLevitin.lean:208 margolus_levitin_actio` · **partially** / partially / fix_needs_change  
  The s801 repair made the premise an opaque axiom-Prop with no introduction rule, so `OrthogonalizingEvolution` is uninhabitable anywhere in-house: every theorem of this unit (208,   
  ↳ evidence: grep -rn OrthogonalizingEvolution PhysProof: no `def … : OrthogonalizingEvolution` or `⟨_,_,_,_,_⟩` term anywhere; QuantumSpeedLimitDatumTest.lean:60-61 states 'nothing inhabits it'. Census: margolus_  
  ↳ fix: Replace the opaque axiom with a definitional predicate that a finite-dimensional witness can inhabit, e.g. `def ArisesFromOrthogonalizingEvolution (E τ : ℝ) : Prop := ∃ (  
  ↳ **verifier:** Drop 'consistent only through the empty model' (countermodel above). Drop the criticism of the dashboard word 'discharged' — 'discharges ... via the principled axiom' is the project's honest vocabulary and names the axiom. Fix hazard the finding misses: turnin
- **U28__audit-21** [major, conf 85, L1] `PhysProof/Foundations/InformationThermodynamics/MargolusLevitin.lean:77-85, :198-201, :9; Therm` · **confirmed** / partially / fix_needs_change  
  The module narrates the quantum-speed-limit gap as requiring 'Stone's theorem + spectral functional calculus for unbounded self-adjoint operators on infinite-dimensional Hilbert sp  
  ↳ evidence: grep -rn orthogonalization_time_bound PhysProof → HilbertSpaceQM.lean:1294 (theorem), :1344 (assert_no_sorry), Validation/QuantumSpeedLimitTest.lean:582 (consumer), MandelstamTammConstant.lean:10,72 (  
  ↳ fix: (1) Docstring fix now (L1): in MargolusLevitin.lean state that the MT form is proved (orthogonalization_time_bound) and that the ML axiom's bounded-operator case is prova  
  ↳ **verifier:** The repricing number is not supported and should not be written into the registry. ML §2 applies cos x ≥ 1 − (2/π)(x + sin x) pointwise in energy and integrates against the SPECTRAL MEASURE of H in ψ; the in-house MT proof is a slope/arccos argument (arccos_su

### U29__audit — 19 findings (1 critical, 5 major, 10 minor, 3 enhancement)

- **U29__audit-001** [critical, conf 97, L2] `PhysProof/Foundations/ItFromBit/Interpreter.lean:459-460 (attribute [implemented_by bfRunImplFa` · **confirmed** / partially / fix_needs_change  
  The @[implemented_by] swap of bfRun/bfRunOnInput onto a 4096-cell, non-negative-pointer ByteArray interpreter is NOT extensionally equal to the spec (tape : Int → UInt8), so `nativ  
  ↳ evidence: Probe (scratchpad/agents/U29/probe1.lean, `lake env lean`): `def negProg := [.moveLeft, .increment, .output]`; `#eval bfRunOnInput negProg [] 10` prints `some [0]` (fast path drops the write at pointe  
  ↳ fix: (1) Restore honesty of the trust narration: state in Interpreter.lean §6 that the implemented_by target is provably inequivalent to bfRun and that native_decide over bfRu  
  ↳ **verifier:** Severity critical stands: False is derivable in this environment. Two corrections. (a) The claim that the section docstring narrates this as 'merely compiler trust' MISREADS lines 346-368, which already disclose the deeper assumption; the defect is the weaker 
- **U29__audit-002** [major, conf 95, L1] `PhysProof/Foundations/ItFromBit/Interpreter.lean:355-364` · **confirmed** / novel / fix_ok  
  The s787 trust paragraph says 'It is now true again, for 81 of the 88 sites … Seven sites still use native_decide … bitmap_correct_{zero,nonzero}_tail and the five scan_iter_frame_  
  ↳ evidence: grep -c 'by native_decide|:= native_decide|native_decide$|<;> native_decide' over the unit: GapCorrectnessFrames 6, GapCorrectnessStructureScanChecks 24, GapCorrectnessStructureNative 12, GapCorrectne  
  ↳ fix: Rewrite the paragraph with the measured numbers (41 sites; 23-axiom closure on gapDetectorBitmap_correct and unary_bitmap_agree; only the UNARY chain — gapDetectorUnary_c  
  ↳ **verifier:** Count is 42, not '~41'. Two things the finder should soften. (a) 'Nothing headline depends on them' is DEFENSIBLE as written: docs/AXIOM-LEDGER.md fixes 'headline' as the 19 anchors, and .axiom-closure-census.json shows it_from_bit / gapDetectorUnary_correct a
- **U29__audit-003** [major, conf 97, L1] `PhysProof/Foundations/ItFromBit/Brainfuck.lean:317-324 (bfParse) and 278-283 (parseLoop)` · **confirmed** / novel / fix_ok  
  Docstrings claim `parseLoop` 'Returns none on error' and `bfParse` 'Returns none if brackets are mismatched'. parseLoop is total-and-accepting (no branch returns none), so an unmat  
  ↳ evidence: Probe1 #eval: `bfParse "]"` = some []; `bfParse "["` = some [loop []]; `bfParse "+]"` = some [increment]; `bfParse "]]]"` = none. Source: every match arm of parseLoop (lines 286-313) returns `some`/`d  
  ↳ fix: Either (a) correct the docstrings to say the parser is total and lenient (unmatched '[' is closed at end of input, a single trailing ']' is dropped) and that `parse_instr  
  ↳ **verifier:** Line numbers are wrong and must be corrected: parseLoop's docstring is at Brainfuck.lean:397-402 and its def at :403-433; bfParse's docstring is at :435-439 and its def at :440-444 (the finder's 278-283 / 317-324 point at BFState.write and BFStep). Substance a
- **U29__audit-004** [major, conf 92, L2] `PhysProof/Foundations/ItFromBit/HardwareInTheLoop.lean:120-134 (HardwareSpec, hardware_preserve` · **confirmed** / partially / fix_needs_change  
  `hardware_preserves_gap_detection` is a bare instantiation of its own hypothesis (`hspec prog input fuel [1] hgap`) — conclusion is a special case of the ∀ hypothesis with no conte  
  ↳ evidence: Body at line 134 is literally `hspec prog input fuel [1] hgap`. `#print axioms hardware_preserves_gap_detection` → no axioms (it is a projection). grep 'HardwareSpec' outside the file → zero consumers  
  ↳ fix: (1) Reclassify the record as `specified` (conditional-form: conclusion is an instance of the hypothesis). (2) Add the missing content: `theorem hardwareSpec_satisfiable :  
  ↳ **verifier:** I PROVED the missing content, so this is now a landed lemma rather than an estimate. agents/U29V/p3.lean: `bfRunOnInput_out_unique` (from bfRunOnInput_fuel_ge at both fuels lifted to max) then `hardwareSpec_satisfiable : exists e, HardwareSpec e` via a Classic
- **U29__audit-009** [major, conf 90, L3] `.sorry-db records for PhysProof/Foundations/ItFromBit/GapCorrectness.lean:489 gapDetectorBitmap` · **partially** / partially / fix_needs_change  
  All of these are recorded `done / genuine` although their kernel closure contains 1-23 generated `native_decide` axioms that (finding 001) are discharged through an `implemented_by  
  ↳ evidence: .sorry-db: 'done genuine GapCorrectness.lean 489 gapDetectorBitmap_correct []' (empty tags) and siblings; .axiom-closure-census.json impure entries: gapDetectorBitmap_correct 23 axioms, unary_bitmap_a  
  ↳ fix: L3 (taxonomy): add a `compiler-trusted` tag (or proof_kind sub-bucket) and apply it to every record whose census closure contains a `_native.native_decide` axiom; surface  
  ↳ **verifier:** Downgrade to minor and restate as an instrument-JOIN gap rather than a misclassification: two censuses now both see these declarations (.sorry-db proof_kind and .axiom-closure-census.json / .kernel-trust-report.json) and nothing joins them, so no single surfac
- **U29__audit-011** [major, conf 93, L2] `PhysProof/Foundations/ItFromBit/GapCorrectnessFrames.lean:221-289 (scan_iter_frame_0/255/010/10` · **confirmed** / partially / fix_needs_change  
  18 of the unit's ~41 live `native_decide` sites — including the five scan_iter_frame_* checks the docstrings call 'the largest compiler-trusted goals left in the repository' (5 × ~  
  ↳ evidence: Per-name occurrence counts across the 14 ItFromBit files (grep -c): scan_iter_frame_phase14 → 2 (its own def + header bullet), scan_iter_frame_0 etc. → only the def + one `exact` inside scan_iter_fram  
  ↳ fix: L2: (a) either delete the 18 dead native_decide theorems + their check `def`s (and drop the Frames import from Native), or move them into a non-imported `GapCorrectnessAr  
  ↳ **verifier:** Count correction: 19 of 42 (not '18 of ~41'); the finder missed scanBody_suffix_noInput and listed three aggregators (scan_iter_frame_phase14, bitmap_run_at_position, scanBody_cell10_correct) as native_decide sites when they are dead `exact`-composition theore

### U30__audit — 15 findings (1 critical, 3 major, 5 minor, 6 enhancement)

- **U30__audit-001** [critical, conf 98, L3] `PhysProof/Foundations/ItFromBit/TuringComplete.lean:4284 multiStepSimulation (hWfPC binder at :` · **confirmed** / novel / fix_ok  
  The well-formedness hypothesis `hWfPC : ∀ s : RMState rm.numRegisters, rmStep rm s = none → s.pc < rm.instructions.length` is UNSATISFIABLE for every register machine, so both head  
  ↳ evidence: Kernel probe /tmp/claude-1000/-home-mischa-projects-PhysProof/acb3d66c-5778-40c3-8a24-b89d8a33e7d2/scratchpad/agents/U30/probe1.lean: `theorem hWfPC_unsat (rm : RegisterMachine) : ¬ (∀ s : RMState rm.  
  ↳ fix: Preserve strength by replacing the universally-quantified hWfPC with the hypothesis that is actually consumed: `hpcFinal : sₙ.pc < rm.instructions.length` (or the sharper  
  ↳ **verifier:** Line corrections: multiStepSimulation is declared at 4284 (hWfPC binder 4293-4294); brainfuck_simulates_register_machine_from_zero at 4383 (hWfPC binder 4392-4393, conclusion 4398-4400); the single consuming site is 4323 (`have hpc := hWfPC s₀ hstep`), not ~43
- **U30__audit-002** [major, conf 95, L3] `PhysProof/Foundations/ItFromBit/TuringComplete.lean:4384 brainfuck_simulates_register_machine_f` · **confirmed** / novel / fix_ok  
  Independently of finding 001, the capstone's conclusion `∃ n bfFinal, BFMultiStep n (compile rm, BFState.initial []) ([], bfFinal)` asserts only that the compiled BF program HALTS;  
  ↳ evidence: Statement text at PhysProof/Foundations/ItFromBit/TuringComplete.lean:4399-4400 and :4301-4304; `haltSimulation_of_halt` :4183-4186 likewise returns only `([], bfFinal)`. The ingredients for the stron  
  ↳ fix: Strengthen (never weaken) the conclusion: `∃ n bfFinal, BFMultiStep n (compile rm, BFState.initial []) ([], bfFinal) ∧ bfFinal.pointer = 0 ∧ bfFinal.tape 0 = 0 ∧ ∀ i : Fi  
  ↳ **verifier:** One under-claim in the finding, found while verifying: the module paper states the SINGLE-STEP theorem in a form the Lean does not prove. Papers/modules/PhysProof_Foundations_ItFromBit_TuringComplete.html:194 reads 'if bfEncodesRM (n) (s) (bf) and the machine 
- **U30__audit-003** [major, conf 92, L3] `PhysProof/Foundations/ItFromBit/TuringComplete.lean:1-40 dashboard header (label 'Turing Comple` · **confirmed** / partially / fix_needs_change  
  No theorem in the file establishes Turing completeness. Every simulation theorem requires `rm.instructions.length ≤ 256` and `rmTraceSmall` (all registers < 256 along the whole tra  
  ↳ evidence: Binders: PhysProof/Foundations/ItFromBit/TuringComplete.lean:4290 `hSmall : rm.instructions.length ≤ 256`, :4300 `hRegsSmall : rmTraceSmall rm s₀ fuel`; RegisterMachine.lean:213-218 defines rmTraceSma  
  ↳ fix: Honest narration now (L1/L3): rename the header claim to 'BF simulates bounded register machines (UInt8 cells, ≤256 instructions)', state in the module docstring and the   
  ↳ **verifier:** Two corrections. (1) The finding's framing risks an over-correction: the tape here is `Int → UInt8`, i.e. UNBOUNDED tape with 8-bit cells, and BF in that model IS Turing-complete (multi-cell bignum encodings). So the honest narration is 'this file proves simul
- **U30__audit-004** [major, conf 97, L1] `PhysProof/Foundations/ItFromBit/TuringComplete.lean:111-138 REFERENCES block` · **confirmed** / novel / fix_needs_change  
  Four of the six REFERENCES entries resolve to publications unrelated to the claim they are attached to (auto-resolved DOI junk): 'Standard compiler correctness' → doi 10.26226/morr  
  ↳ evidence: Crossref API lookups 2026-09-05: api.crossref.org/works/10.1520/e3233 → ASTM forensic tape analysis standard; /10.1201/9781482269772-103 → CRC Press 1999 chapter fragment; /10.2307/1578007 → Jones & C  
  ↳ fix: Delete the four junk entries; keep Böhm (1964) and the esolangs/Mueller (1993) BF reference (already in the header `ref:`), and if a compiler-correctness citation is want  
  ↳ **verifier:** Sharpen the count. THREE entries resolve to flatly unrelated publications — 'Standard BF tape preservation argument' → ASTM forensic tape analysis (matched on the word 'tape'), 'Follows dispatchBlock_matching_inc proof pattern' → a CRC book fragment (matched o

### U31__audit — 21 findings (4 major, 15 minor, 2 enhancement)

- **U31__audit-001** [major, conf 95, L1] `PhysProof/Foundations/Metatheory/Soundness.lean:333 axiom typeCheck_sound` · **confirmed** / partially / fix_needs_change  
  `typeCheck_sound` is declared as an AXIOM but is a one-line THEOREM at the current statement: its hypothesis `typeCheck env decl fuel = .accepted` is refutable because `typeCheck`   
  ↳ evidence: Probe (scratchpad/agents/U31/probe1.lean): `theorem typeCheck_sound_is_a_theorem (env decl fuel) : typeCheck env decl fuel = .accepted → ∃ u, HasType env decl.uvars [] decl.type (.sort u) := fun h =>   
  ↳ fix: L1: replace `axiom typeCheck_sound ... ` with `theorem typeCheck_sound ... := fun h => nomatch h` (statement unchanged, strength preserved) and re-docstring it as VACUOUS  
  ↳ **verifier:** FIX NEEDS CHANGE, two ways. (1) Honest-count hazard the fix does not address: NEITHER vacuity detector recognises this closure shape. scripts/detect-vacuous.py matches only True-conclusions / exists-True / True-typed fields; scripts/detect-exfalso-vacuous.py m
- **U31__audit-002** [major, conf 88, L3] `PhysProof/Foundations/Metatheory/Soundness.lean:200 axiom IsDefEq.closedN' (also :247 IsDefEq.i` · **confirmed** / partially / fix_needs_change  
  PhysProof's `IsDefEq.closedN'` is STRONGER than the Lean4Lean theorem it claims to cite ('Proved in Lean4Lean as IsDefEq.closedN'') and is FALSE in the intended model. Upstream `Is  
  ↳ evidence: WebFetch raw.githubusercontent.com/digama0/lean4lean/master/Lean4Lean/Theory/Typing/Lemmas.lean (2026-09-05): `theorem IsDefEq.closedN' (H : env.IsDefEq U Γ e1 e2 A) (hΓ : CtxClosed Γ) : e1.ClosedN Γ.  
  ↳ fix: L3 (statement change, strengthens honesty, does not weaken content that was ever provable): add the upstream side conditions as hypotheses — `IsDefEq.closedN' … (hΓ : Lea  
  ↳ **verifier:** FIX NEEDS CHANGE: the restated hypotheses are incomplete. Upstream closedN' also carries a section `variable (henv : OnTypes env fun _ e A => e.ClosedN /\ A.ClosedN)` -- an ENVIRONMENT-level closedness condition, needed for the `extra` (environment-defeq) cons
- **U31__audit-003** [major, conf 92, L2] `PhysProof/Foundations/Metatheory/Lean4LeanAdapter.lean:241 opaque AgreesWithLean4Lean; :64-65, ` · **confirmed** / novel / fix_needs_change  
  The adapter's header promises 'Glue axioms linking PhysProof's `IsDefEq env n ctx e e' α` to the to-be-imported `env.IsDefEq`' and 'We axiomatize the direction PhysProof needs (IsD  
  ↳ evidence: grep -n 'IsDefEq' PhysProof/Foundations/Metatheory/Lean4LeanAdapter.lean → only prose/comment hits; the four axioms at :269-323 mention no `IsDefEq`/`HasType` term. `grep -rn AgreesWithLean4Lean PhysP  
  ↳ fix: L2: either (a) add the missing bridge as an explicit, named axiom `IsDefEq_agrees : IsDefEq env n ctx e e' α → AgreesWithLean4Lean env n ctx e e' α` (so the discharge com  
  ↳ **verifier:** FIX NEEDS CHANGE. Option (a) -- adding `axiom IsDefEq_agrees : IsDefEq ... -> AgreesWithLean4Lean ...` -- is the s579 AVOID pattern the project has repeatedly named (discharging an axiom by introducing a new one), and it would ALSO need a reverse-direction axi
- **U31__audit-008** [major, conf 88, L3] `PhysProof/Foundations/Metatheory/RevElephantTaxonomy.lean:174 classifyPhenomenon (and :56-59 he` · **confirmed** / novel / fix_ok  
  The Lean `ProofKind` (Awareness/Core.lean:115) has FIVE constructors and the §5 bijection `ProofKind ≃ Phenomenon` is built on that, but the honest-count framework this module clai  
  ↳ evidence: `grep -n 'inductive ProofKind' -A6 PhysProof/Foundations/Awareness/Core.lean` → genuine/specified/axiomDischarged/vacuous/unclassified; `grep -rn 'warrantEmpty\|inhabitationOnly\|warrant_empty' --incl  
  ↳ fix: L3 (taxonomy; paper-touching): decide the Lean-side treatment and record it — either (a) extend `ProofKind` with `warrantEmpty` and `inhabitationOnly`, extend `Phenomenon  
  ↳ **verifier:** FIX OK, and option (b) is the one to take. The fix correctly prices option (a) as paper-touching L3, but under-prices it in one place worth recording: extending ProofKind to seven constructors would change the Cech coefficient group at SheafOfSorries.lean:240 

### U32__audit — 25 findings (2 critical, 4 major, 13 minor, 6 enhancement)

- **U32__audit-001** [critical, conf 95, L3] `PhysProof/Foundations/Pregeometry/BenincasaDowkerAction.lean:136 (orderIntervalCount), :271 (be` · **confirmed** / novel / fix_needs_change  
  `benincasaDowkerAction` is NOT the Benincasa-Dowker action. BD 2010 eq.(13) reads (1/hbar) S^(2)[C] = N - 2N_1 + 4N_2 - 2N_3 where N_i = number of (i+1)-element INCLUSIVE order int  
  ↳ evidence: Probe /tmp/.../scratchpad/agents/U32/probe1.lean (compiles, pure kernel): `orderIntervalCount x y k = (openCausalInterval x y).card.choose k` (via Finset.powersetCard_eq_filter + card_powersetCard); `  
  ↳ fix: L3 (statement/definition change). Redefine `orderIntervalCount x y k := if (openCausalInterval x y).card = k then 1 else 0` (or define N_k directly as a pair count) and s  
  ↳ **verifier:** Severity critical is right; the claim is right; the FIX needs a correction and an enlarged blast radius. (1) The finder's proposed corrected table ('-2, +4, -2 with N-term 1') is one of two defensible normalisations but it is not the one the file's own machine
- **U32__audit-002** [critical, conf 92, L3] `PhysProof/Foundations/Pregeometry/Triangle.lean:9,49-51,112,166-168,204-207 (+ Validation/Quant` · **confirmed** / novel / fix_needs_change  
  The Triangle's causal-set vertex is "BD 2-chain action = 6 (Benincasa-Dowker 2010)" and the REFERENCES block states "BD 2D action on a 2-chain evaluates to exactly 6" as a claim of  
  ↳ evidence: arXiv:1001.2725 eq.(13): S^(2) = N - 2N_1 + 4N_2 - 2N_3; 2-chain: 2 - 2*1 = 0. Triangle.lean:112 attributes "evaluates to exactly 6" to the paper DOI 10.1103/PhysRevLett.104.181301; Triangle.lean:49-5  
  ↳ fix: L3. (a) Correct the REFERENCES/docstring attributions: the 6 is a PhysProof artifact of a since-corrected definition, not a paper value. (b) Replace the causal-set vertex  
  ↳ **verifier:** Severity critical stands. Two corrections to the fix. (1) There is a cheap, immediately-honest first step the finder skipped: the Measurement `bd_2d_chain_action` (BenincasaDowkerTest.lean:231-240) carries `source := 'PhysProof session 254; Benincasa & Dowker 
- **U32__audit-003** [major, conf 90, L3] `PhysProof/Foundations/Pregeometry/FaithfulEmbedding.lean:274-279 (VolumeFaithfulEmbedding.inter` · **confirmed** / novel / fix_ok  
  The "number half" condition measures the volume of the IMAGE POINT SET `map '' Set.Icc x y` (finitely many points) rather than the Alexandrov set of the target `{m | M.causalOrder   
  ↳ evidence: Probe probe1.lean `finiteNull_no_volumeFaithfulEmbedding`: (x : C) -> (hfin : ∀ S, S.Finite → M.volume S = 0) -> IsEmpty (VolumeFaithfulEmbedding C M), pure kernel, using `(Set.finite_Icc x x).image _  
  ↳ fix: L3 (statement change, strength-preserving): replace the field by `interval_volume : ∀ x y, M.volume {m | M.causalOrder (map x) m ∧ M.causalOrder m (map y)} = causalVolume  
  ↳ **verifier:** Fix is correct and strength-preserving: `interval_volume : forall x y, M.volume {m | M.causalOrder (map x) m /\ M.causalOrder m (map y)} = causalVolume x y` still admits countingEmbedding (for countingSpacetime that set IS the coercion of Finset.Icc x y) and s
- **U32__audit-004** [major, conf 92, L3] `PhysProof/Foundations/Pregeometry/CausalDynamicalTriangulations.lean:143-162 (FoliatedMesh) wit` · **confirmed** / novel / fix_needs_change  
  `SimplicialMesh.positive : ∀ v w, v ≠ w → 0 < edgeLengthSq v w` makes EVERY pair of distinct vertices an "edge" (nonzero length), so `FoliatedMesh.causalEdge` forces all time slice  
  ↳ evidence: Probe probe1.lean: `foliatedMesh_slices_close : ∀ F v w, (F.timeSlice v : ℤ) - F.timeSlice w ∈ {-1,0,1}` and `foliatedMesh_numSlices_le_two : ∀ F : FoliatedMesh d, F.numSlices ≤ 2`, both pure kernel (  
  ↳ fix: L3. Give `SimplicialMesh` an explicit edge relation (e.g. `adj : vertices → vertices → Prop` or a `SimpleGraph vertices`) and require positivity only on edges; state `cau  
  ↳ **verifier:** Claim and severity stand. Fix needs scoping corrections. (1) Adding `adj` to SimplicialMesh is not a local change: simplexVolume, cayleyMengerMatrix/Volume, hingeArea and Hinge.card_eq all consume edgeLengthSq on arbitrary vertex pairs and would need a total-m
- **U32__audit-005** [major, conf 92, L3] `PhysProof/Foundations/Pregeometry/DimensionalEmergence.lean:110-112 (graphBallSize), :121-123 (` · **confirmed** / novel / fix_needs_change  
  `graphBallSize x r` filters on `causalVolume x y ≤ r ∨ causalVolume y x ≤ r`. For y INCOMPARABLE to x both intervals are empty (card 0 ≤ r), so every spacelike-separated element li  
  ↳ evidence: Probe probe1.lean: `incomparable_mem_ball_zero : ¬x ≤ y → ¬y ≤ x → y ∈ Finset.univ.filter (fun y => causalVolume x y ≤ 0 ∨ causalVolume y x ≤ 0)` and `center_not_mem_ball_zero : x ∉ (that filter)`, bo  
  ↳ fix: L3. Redefine `graphBallSize x r := (Finset.univ.filter (fun y => (x ≤ y ∧ causalVolume x y ≤ r) ∨ (y ≤ x ∧ causalVolume y x ≤ r))).card` (or use the longest-chain / Hasse  
  ↳ **verifier:** Claim stands; severity 'major' is arguably one notch high because the two definitions are DEAD -- grep over PhysProof shows graphBallSize and volumeScalingDimension appear only in their own file plus two #check lines, so nothing downstream is contaminated. The
- **U32__audit-006** [major, conf 85, L2] `PhysProof/Foundations/Pregeometry/BenincasaDowkerAction.lean:218-228 (bdBeta) vs docstring :221` · **confirmed** / novel / fix_needs_change  
  `bdBeta` code disagrees with its own docstring and with the Dowker-Glaser Table 2 values it cites. Code (even d): 2·(d/2)!/Γ((d+2)/(2d))·c_d^{2/d}; at d=2 this is 2·1/Γ(1)·1 = 2 bu  
  ↳ evidence: Recomputation: c_2 = 2π^{1/2}/Γ(1/2)·2^0/2 = 1; bdBeta 2 = 2·1!/Γ(4/4)·1 = 2 ≠ 4. c_4 = 2π^{3/2}/Γ(3/2)·2^{-1}/12 = π/6; bdBeta 4 = 2·2!/Γ(6/8)·(π/6)^{1/2} = 4·0.7236/1.2254 ≈ 2.36 ≠ 4/√6 ≈ 1.633. `bd  
  ↳ fix: L1/L2: replace the even branch by the Dowker-Glaser expression that yields β_2 = 4, β_4 = 4/√6 (β_d = 2·c_d^{2/d}/Γ((d+2)/d) for even d in their normalisation, matching -  
  ↳ **verifier:** Claim fully confirmed against the primary source (stronger than the finder's 'verify against DG 2013 Table 2'). The FIX as written does not work: the finder's proposed even-d expression beta_d = 2*c_d^(2/d)/Gamma((d+2)/d) yields 2*1/Gamma(2) = 2 at d = 2, NOT 

### U33__audit — 9 findings (1 major, 3 minor, 5 enhancement)

- **U33__audit-001** [major, conf 95, L1 ] `PhysProof/Foundations/ProofEconomy/ExpositionChannel.lean:314 misleading_worse_than_flat (and :` · **confirmed** / partially / fix_ok  
  The headline theorem 'misleading/inverted emphasis is strictly worse than silent (flat)' is witnessed at d = uniformDist (Fin 2). At uniform d the flat exposition IS the faithful o  
  ↳ evidence: Probe (scratchpad/agents/U33/probe1.lean, compiled): (b) `readingCost (uniformDist (Fin 2)) (uniformDist (Fin 2)) < readingCost (uniformDist (Fin 2)) skewCoin` re-proved from friction_value_pos + read  
  ↳ fix: Keep misleading_worse_than_flat (true) but re-docstring it as the Gibbs-strictness instance at even difficulty. ADD (L1, ~30 LOC, proofs in probe1.lean) `hardFirst : FinD  
  ↳ **verifier:** Degenerate witness / witness-depth over-claim. ExpositionChannel.lean:314 misleading_worse_than_flat is TRUE but is the Gibbs-strictness instance at d = uniform, where flat IS faithful; the true-inversion excess -(p log 2(1-p) + (1-p) log 2p) is exactly ZERO a

### U34__audit — 25 findings (5 major, 15 minor, 5 enhancement)

- **U34__audit-001** [major, conf 95, L3] `PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean:1052-1056 (strongSubadditivity_axio` · **confirmed** / partially / fix_needs_change  
  The axiom docstring says 'downstream QuantumDarwinism, HolographicEntropy, and Redundancy code trusts SSA' and the dashboard/narrative says 'strong subadditivity governs all quantu  
  ↳ evidence: grep -rn 'strongSubadditivity' PhysProof --include='*.lean' | grep -v DensityOperator.lean → only comment lines and HolographicEntropyCone's unrelated `strongSubadditivity_of_submodular`. .axiom-closu  
  ↳ fix: Rewrite the 'Promoting to an axiom makes the dependency honest: downstream … trusts SSA' paragraph to state the live fact: the axiom currently has no consumer; every obje  
  ↳ **verifier:** Keep the finding, narrow it, and take option (a) only. (1) Scope: this is a one-site docstring repair at DensityOperator.lean:1051-1056 -- the project already states the correct fact in docs/AXIOM-LEDGER.md and in QuantumInfoBridge.lean's s841-refreshed block,
- **U34__audit-002** [major, conf 90, L2] `PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean:1090 strongSubadditivity_axiom` · **partially** / partially / fix_needs_change  
  The axiom's retirement plan does not name an in-house PhysProof file + LOC as PROTOCOLS.md requires ('the plan must name a PhysProof file and rough LOC'); it is not registered in P  
  ↳ evidence: grep -n 'strongSubadditivity' PhysProof/Axioms/MathLibDebt.lean docs/YANG-MILLS-CONSTRUCTION.md → no hits. PROTOCOLS.md:52-56 (silent-findings policy). The three named bullets (unitary invariance of v  
  ↳ fix: Add a '## Retirement plan' block naming PhysProof/Foundations/QuantumDarwinism/QuantumInfoBridge.lean as the landing file with the three lemmas as named targets (`vonNeum  
  ↳ **verifier:** Downgrade major -> enhancement and restate as a FORM defect, not a tracking gap. What genuinely does not comply is the docs/AXIOM-DISCHARGE-PROTOCOL.md s397 charter banner, which asks every axiom's plan to read 'retires via in-house proof in <file>, ~Y LOC, ch
- **U34__audit-006** [major, conf 97, L1] `PhysProof/Foundations/QuantumDarwinism/Redundancy.lean:90-96 (REFERENCES: 'Zurek 2009'), :101-1` · **confirmed** / partially / fix_needs_change  
  The machine-enriched REFERENCES blocks attach wrong DOIs / arXiv ids / abstracts to named citations: e.g. 'Zurek 2009 (Nature Physics 5:181)' carries arxiv 1001.2563v1 and the abst  
  ↳ evidence: sed -n 86,93p Redundancy.lean → 'arxiv: 1001.2563v1 / abstract: These TASI lectures consider low mass hidden sectors from Hidden Valleys, Quirks and Unparticles…'. sed -n 96,146p Einselection.lean. Ge  
  ↳ fix: Purge the mismatched `doi:/arxiv:/abstract:/open_access:` sub-lines from the affected entries (keep the human-written `url:` and quote line), and add a title-similarity g  
  ↳ **verifier:** The GENERATOR half of the proposed fix is already implemented and must not be re-proposed. Session 738 (commit adfa367bf, 'citation-graft guard + 37 false enrichments removed corpus-wide') added exactly the gate the finding asks for: scripts/enrich-references.
- **U34__audit-016** [major, conf 97, L3] `PhysProof/Foundations/QuantumDarwinism/Envariance.lean:993-1041 FineGrainingAxiom / born_rule_f` · **confirmed** / novel / fix_needs_change  
  The headline 'Born rule from envariance' does not use envariance. `henv_axiom : EnvarianceAxiom d prob sd` is never consumed (nor `hd`, `hprob_nonneg`, nor the first conjunct of `h  
  ↳ evidence: PROBE (compiles, pure kernel): scratchpad/agents/U34/probe1.lean `probe_born_without_envariance (sd) (prob) (hprob_sum) (hfine2 : ∃ c, ∀ i, prob i = c * sd.coefficients i ^ 2) : ∀ i, prob i = sd.coeff  
  ↳ fix: (1) Reclassify both as `specified` (conditional-form) in .sorry-db and say so in the docstrings; (2) restate `FineGrainingAxiom` as genuine Kolmogorov additivity of coars  
  ↳ **verifier:** Confirmed at major; three corrections to the fix. (1) Do NOT hand-edit `.sorry-db` proof_kind to 'specified'. `scripts/classify-proof-kind.py` RECOMPUTES proof_kind from the detector reports on every `make honesty`, so a manual retag is reverted at the next se
- **U34__audit-018** [major, conf 98, L3] `PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcast.lean:302-330 classicalCorrelation, :35` · **confirmed** / partially / fix_needs_change  
  `quantumDiscord ρ` is provably identically zero for every bipartite density operator: `classicalCorrelation ρ` is the sSup of the set {r | ∃ b, r ≤ S(ρ) ∧ 0 ≤ r ∧ ∀ k, 0 ≤ measOutc  
  ↳ evidence: PROBE (compiles, pure kernel): scratchpad/agents/U34/probe1.lean `probe_classicalCorrelation_eq (ρ) : classicalCorrelation ρ = vonNeumannEntropy ρ` and `probe_quantumDiscord_eq_zero (ρ) : quantumDisco  
  ↳ fix: Land `quantumDiscord_eq_zero` in the file as the honest statement of the current object (it is a 10-line theorem; the probe is the proof), retag `def quantumDiscord` in .  
  ↳ **verifier:** The finding survives and its real content is the SURFACE gap, which should be stated as the headline: a disclosure living in a comment INSIDE a proof body is invisible to every published surface, and all three published surfaces still sell discord as real -- @

### U35__audit — 10 findings (2 major, 5 minor, 3 enhancement)

- **U35__audit-001** [major, conf 92, L1] `PhysProof/Geometry/Riemannian/HodgeStar.lean:298 (def hodgeStar); 316 (hodgeStar_hodgeStar_basi` · **confirmed** / partially / fix_ok  
  Nothing in the module pins `hodgeStar` to BE the Hodge star. The module header (line 40) and the def's own docstring (line 288) both state the operator 'is defined by the relation   
  ↳ evidence: Probe /tmp/claude-1000/-home-mischa-projects-PhysProof/acb3d66c-5778-40c3-8a24-b89d8a33e7d2/scratchpad/agents/U35/p2.lean compiles with ZERO errors: it defines `hodgeStarNeg` identical to `hodgeStar`   
  ↳ fix: Add the characterizing property as a theorem, preserving statement strength: `theorem hodgeStar_wedge_basis (S T : Finset (Fin n)) (h : S.card = T.card) : ebasis S * hodg  
  ↳ **verifier:** MODERATE (not major) -- unpinned construction: PhysProof/Geometry/Riemannian/HodgeStar.lean:288-291 (hodgeStar docstring) and :40 (module header) assert the characterizing relation alpha ^ *beta = <alpha,beta> vol, which is stated nowhere in Lean and is not im
- **U35__audit-002** [major, conf 95, L2] `PhysProof/Geometry/Riemannian/HodgeStar.lean:1-30 (dashboard header, `blocks: ym_action`), 298 ` · **partially** / already_handled / fix_needs_change  
  The completed Hodge star has zero consumers and the Yang-Mills road it claims to unblock runs on a rival object. `hodgeStar` and `codifferential` are referenced nowhere outside the  
  ↳ evidence: `grep -rn 'hodgeStar' --include='*.lean' PhysProof/` returns only PhysProof/Geometry/Riemannian/HodgeStar.lean and PhysProof/Geometry/FiberBundle/Curvature.lean (the latter's hits are all `hodgeStarLi  
  ↳ fix: Two steps, both statement-preserving. (a) L1: correct the Curvature.lean:650-663 docstring -- HodgeStar.lean exists and is proved, but supplies a linear-algebra-level sta  
  ↳ **verifier:** ENHANCEMENT (not major, not a defect): HodgeStar.lean's linear-algebra star and Curvature.lean's manifold-level `hodgeStarLieAlg2Form := id` are two objects at two levels with no bridge between them. The gap is real and worth closing (finder's part (b), L2), b

### U36__audit — 22 findings (7 major, 12 minor, 3 enhancement)

- **U36__audit-001** [major, conf 97, L3] `PhysProof/Geometry/FiberBundle/Connection.lean:254 structure ConnectionForm` · **confirmed** / partially / fix_needs_change  
  `ConnectionForm G P M PB` is a SUBSINGLETON -- there is exactly one connection on every principal bundle in this framework. HALF of this is already known and documented: `connectio  
  ↳ evidence: Kernel probe, pure kernel: `theorem forced (ω : ConnectionForm G P M PB) (p : P) (v : TangentData P) : ω.form.apply p v = ⟨v.coords⟩ := by rw [ω.form_apply_basePoint_indep p v]; exact ω.reproduces_fun  
  ↳ fix: L1 for the theorem, L3 for the repair. (a) Land `ConnectionForm.apply_eq_coords` and `instSubsingletonConnectionForm` in Connection.lean (~10 LOC, the probe verbatim; the  
  ↳ **verifier:** CONFIRMED, but not novel -- pre-recorded at META/horizontallift-program-2026-08-02.md:553-558 (s787, '### Collateral finding, not pursued here') as an unverified conjecture explicitly deferred to the gauge layer. The defect is that 115 sessions later it is sti
- **U36__audit-002** [major, conf 95, L1] `PhysProof/Geometry/FiberBundle/GaugeQuotient.lean:131 def GaugeQuotientSpace` · **confirmed** / partially / fix_ok  
  `GaugeQuotientSpace PB` -- documented as 'the true physical configuration space A/G of Yang-Mills theory', with dashboard `difficulty: hard` and REFERENCES to Singer 1978 (Gribov a  
  ↳ evidence: Kernel probe: `theorem gq_subsingleton : Subsingleton (GaugeQuotientSpace PB)` and `theorem gauge_equiv_total (a b : ConnectionForm G P M PB) : GaugeEquivalent a b` both elaborate, depending only on [  
  ↳ fix: Keep the construction (it is the right shape) but stop narrating unreachable content. Add to GaugeQuotient.lean a kernel-checked `gaugeQuotient_subsingleton` theorem plus  
  ↳ **verifier:** CONFIRMED as stated. Add: the collapse's reach into the gauge-orbit layer was already flagged in the abstract at META/horizontallift-program-2026-08-02.md:556; nothing in GaugeQuotient.lean carries it. Prefer annotating `difficulty: hard` over downgrading it (
- **U36__audit-003** [major, conf 96, L3] `PhysProof/Geometry/FiberBundle/Connection.lean:360 def ConnectionForm.IsFlat` · **confirmed** / novel / fix_ok  
  `IsFlat` is UNSATISFIABLE: no connection over a nonempty base is flat. The module header lists it as a main definition ('`ConnectionForm.IsFlat` -- the connection has zero curvatur  
  ↳ evidence: Kernel probe, pure kernel: `theorem no_connection_is_flat (x : M) (ω : ConnectionForm G P M PB) : ¬ ConnectionForm.IsFlat ω := by intro hflat; obtain ⟨U, hxU, σ, h⟩ := hflat x; have := h x hxU ⟨x, fun  
  ↳ fix: L3 statement change. Do not weaken: the honest fix is finding 001's repair (give TangentData a horizontal/vertical split so the pullback σ*ω is not forced to be the ident  
  ↳ **verifier:** CONFIRMED and novel. Add the cross-surface site: Papers/modules/PhysProof_Geometry_FiberBundle_Connection.html:158 carries the same inverted gloss and must be corrected with the Lean docstring.
- **U36__audit-004** [major, conf 96, L1] `PhysProof/Geometry/FiberBundle/Connection.lean:386 def ConnectionForm.horizontalLift` · **confirmed** / novel / fix_needs_change  
  `horizontalLift ω p v` returns the ZERO tangent vector for every ω, p and v. Its docstring states the defining property -- 'the horizontal lift is the unique horizontal vector v^h   
  ↳ evidence: Kernel probe, pure kernel: `theorem lift_is_zero (ω : ConnectionForm G P M PB) (p : P) (v : TangentData M) : ConnectionForm.horizontalLift ω p v = ⟨p, fun _ => (0 : ℝ)⟩` and `theorem horiz_is_zero (ω   
  ↳ fix: L1 now, L3 for the real repair. Land `horizontalLift_eq_zero` and `mem_horizontalSpace_iff` as theorems in Connection.lean (~10 LOC, the probe verbatim) so the collapse i  
  ↳ **verifier:** CONFIRMED and novel. Fix corrections: drop the proposed `horizontalLift_projects` (definitionally `rfl`, adds a fourth inhabitation-only lemma); and note that adding a sorry-bearing `horizontalLift_dpi_unconditional` is L3 (new open sorry + .sorry-db record), 
- **U36__audit-006** [major, conf 97, L1] `PhysProof/Geometry/FiberBundle/Connection.lean:1818 theorem holonomyGroup_one_mem` · **confirmed** / novel / fix_ok  
  The docstring opens with '**⚠ VACUOUS AS OF SESSION 788 -- this theorem currently proves nothing.** It consumes `parallelTransport_const_loop`, and so inherits that theorem's depen  
  ↳ evidence: .axiom-closure-census.json: PhysProof.holonomyGroup_one_mem -> {'module': 'PhysProof.Geometry.FiberBundle.Connection', 'axioms': ['sorryAx']} -- sorryAx alone, no ODE axioms. Same for PhysProof.parall  
  ↳ fix: L1: replace the stale warning block with the same status paragraph `parallelTransport_const_loop` already carries -- 'Through s839 this was vacuous via the jointly-incons  
  ↳ **verifier:** CONFIRMED and novel. Strengthen the provenance: git log -S'VACUOUS AS OF SESSION 788' shows s845 (ce446ca23) ran a deliberate prose sweep that corrected parallelTransport_const_loop's identical warning and skipped holonomyGroup_one_mem -- a missed site in an e
- **U36__audit-013** [major, conf 95, L1] `PhysProof/Geometry/FiberBundle/BundleHorizontalLift.lean:503 and :576-581 (§ S5e)` · **confirmed** / novel / fix_needs_change  
  Two present-tense passages assert a live build guard that was deleted 62 sessions ago. :503 — 'the original PUnit derivation is again expressible from the global axioms, which is w  
  ↳ evidence: `grep -n 'cooccurrence' PhysProof.lean` -> line 11 (import) and line 553 'RETIRED s840: `assert_axiom_cooccurrence_confined` is GONE'. `grep -rn 'assert_axiom_cooccurrence_confined ' --include=*.lean   
  ↳ fix: L1: put an s840 status banner at the head of § S5e in the same voice the module already uses for its other corrections — 'RESOLVED s840: both axioms deleted; the pair is   
  ↳ **verifier:** CONFIRMED. Fix must cover FIVE sites, not two: BundleHorizontalLift.lean:503, :564, :576-581 and the :473-475 section header; HorizontalVelocity.lean:106-107 ('keeps pinning the two vacuous carriers'); and, in the same stale-s840 class, Connection.lean:1024 an
- **U36__audit-014** [major, conf 95, L1] `PhysProof/Geometry/FiberBundle/Curvature.lean:716 IsYangMillsBundle, :734 IsSelfDualBundle, :74` · **confirmed** / partially / fix_ok  
  All three classifying predicates hold for EVERY connection, so the classification they define is empty -- and in particular a connection is simultaneously self-dual and anti-self-d  
  ↳ evidence: Kernel probes. `theorem selfdual_always (PB) (ω) (g) : IsSelfDualBundle PB ω g := rfl` and `theorem ym_always (PB) (ω) (g) (k) : IsYangMillsBundle PB ω g k := rfl` -- both elaborate, closure [propext,  
  ↳ fix: L1, no statement change: extend the module's own PLACEHOLDER_TRIVIAL discipline from the theorems to the three definitions. Add the tag comment and one disclosure line to  
  ↳ **verifier:** CONFIRMED mathematically (all three re-proved, plus the conjunction `IsSelfDualBundle AND IsAntiSelfDualBundle` for every connection). SEVERITY DOWN major -> minor/moderate: Curvature.lean:69-77 already discloses the zero bracket, identity Hodge star and covar

### U37__audit — 21 findings (5 major, 10 minor, 6 enhancement)

- **U37__audit-003** [major, conf 97, L1] `PhysProof/Geometry/FiberBundle/ParallelTransportAlong.lean:327-334 (4 pins) and PhysProof/Geome` · **confirmed** / novel / fix_ok  
  Eight `assert_not_axiom_matching ... uses "PhysProof.horizontalLift_ode_existence" / "...ode_uniqueness"` pins guard against axioms that NO LONGER EXIST -- both were DELETED in s84  
  ↳ evidence: Lean probe (lake env lean, importing PhysProof.Geometry.FiberBundle.ParallelTransportAlong): `env.find? \`PhysProof.horizontalLift_ode_existence` -> present: false; same for _uniqueness. `#print axiom  
  ↳ fix: L1: delete the eight vacuous pins. `assert_pure_kernel` is already on every one of the guarded declarations (ParallelTransportAlong.lean:319-325, HorizontalVelocity.lean:  
  ↳ **verifier:** Confirmed, but SEVERITY INFLATED: downgrade major -> minor. No honesty property is left unguarded -- every one of the eight pinned declarations already carries assert_pure_kernel, which forbids ANY non-standard axiom and therefore implies each vacuous pin. The
- **U37__audit-004** [major, conf 96, L1] `PhysProof/Geometry/FiberBundle/HorizontalVelocity.lean:88-92 ('What is honestly open'), :104-10` · **confirmed** / novel / fix_ok  
  The module header narrates an open-debt state that ended ~60 sessions ago, and names a build guard that no longer exists. Three concrete drifts: (1) ':90-91' -- 'The two inconsiste  
  ↳ evidence: Lean probe: `env.find? \`PhysProof.horizontalLift_ode_existence` -> false; same for _uniqueness (importing PhysProof.Geometry.FiberBundle.ParallelTransportAlong, which transitively imports HorizontalV  
  ↳ fix: L1: rewrite the three passages in the past tense and against the current state -- the ODE pair was deleted in s840, its consumers (`horizontalLift_exists`, `horizontalLif  
  ↳ **verifier:** Confirmed; LINE NUMBERS CORRECTED. The 'What is honestly open' bullet is at :83-85 (finder said :90-91) and the 'Honest scope' bullet at :105-108 (finder said :104-107). Severity: downgrade major -> minor for the same reason as 003 -- the drift is narration on
- **U37__audit-005** [major, conf 93, L3] `PhysProof/Geometry/FiberBundle/GaugeTransformation.lean:493 yangMills_gauge_invariant_bundle an` · **confirmed** / partially / fix_ok  
  Two headline-named theorems -- 'The gauge action preserves the Yang-Mills action' and 'The Yang-Mills action is constant on gauge orbits' -- are proved by `rfl` on a DEGENERATE mod  
  ↳ evidence: Lean probe (lake env lean): `example ... : yangMillsActionBundle PB g k omega = 0 := rfl` typechecks for arbitrary PB, g, k, omega -- so the action is the constant 0 function definitionally. Source: C  
  ↳ fix: L3 (taxonomy): register both declarations in `.inhabitation-only.json` (the curated registry the s888 D3b bucket consumes) with the reason 'proved over a constant-zero pl  
  ↳ **verifier:** Confirmed with two corrections. (a) The sub-claim 'nothing outside the comment does [flag it]' is REFUTED: the construction-tautology detector already lists it as undisclosed/medium; the un-remediated part is that .sorry-db still files it as proof_kind genuine
- **U37__audit-013** [major, conf 94, L1] `PhysProof/Geometry/FiberBundle/HorizontalLiftPicard.lean:270-292 (flatHorizontalLift_constDrift` · **confirmed** / novel / fix_needs_change  
  The docstring describes the theorem as 'The flat connection (`gaugePotential = 0`) along which the lift moves at constant fibre velocity `v` ... The horizontal-lift ODE is g'(t) =   
  ↳ evidence: Lean probe (all three examples typecheck under `lake env lean`): (a) `example (D : TrivConnectionData B E) (t : R) : D.liftField t 0 = 0 := by simp [TrivConnectionData.liftField]`; (a') `example (bp b  
  ↳ fix: L1 on the docstring + L1 strengthening. Rewrite the docstring to say what is proved: constant-drift ODE existence, used as the non-degenerate MOTION witness (the lift gen  
  ↳ **verifier:** Confirmed; two corrections. (a) The repeating header bullet is at :70-73, not :77-79. (b) FIX AUTONOMY IS MIS-RATED: rewriting the docstring is L1, but 'drop the spurious hv : ||v|| <= 1 hypothesis' changes a public theorem's binders -- a Lean STATEMENT change
- **U37__audit-018** [major, conf 91, L3] `PhysProof/Geometry/FiberBundle/GaugeTransformation.lean:623-652 (opaque GribovAdmissibleTopolog` · **confirmed** / novel / fix_ok  
  The s787 repair replaced a FALSE unrestricted axiom with one guarded by `opaque GribovAdmissibleTopology (tau) : Prop`. The docstring says the predicate 'adds no content, and it re  
  ↳ evidence: `grep -rn GribovAdmissibleTopology PhysProof/` -> GaugeTransformation.lean:648 (the `opaque` declaration), :687 (axiom binder), :691 (docstring), :739 (docstring), :760 (theorem binder). No producer.   
  ↳ fix: L3 (permanent-marker addition, needs the honest-count taxonomy touched): add the tracked open obligation the repair implies -- `theorem gribovAdmissibleTopology_inhabited  
  ↳ **verifier:** Confirmed, with one nuance that should survive into the fix. The docstring at :642-646 makes two claims and only ONE is unwarranted: 'it removes the falsity by making the discrete topology simply fail to qualify' is sound -- the pre-s787 refutation instantiate

### U38__audit — 14 findings (1 critical, 4 major, 6 minor, 3 enhancement)

- **U38__audit-005** [critical, conf 97, L3] `PhysProof/Geometry/FiberBundle/UnitaryBundleLiftStatementAudit.lean:296 ThirdOrderDemand (docst` · **partially** / already_handled / fix_needs_change  
  `ThirdOrderDemand` — narrated as 'road-002's summit for the constant family', left as an unproved `def : Prop` whose docstring says 'proving it needs the exact second-order expansi  
  ↳ evidence: Probe /tmp/claude-1000/-home-mischa-projects-PhysProof/acb3d66c-5778-40c3-8a24-b89d8a33e7d2/scratchpad/agents/U38/probe3.lean elaborates clean (EXIT=0) and prints: 'PhysProof.UnitaryBundleLift.probe_t  
  ↳ fix: L1/L3: land `rectHolonomy_quatI_quatJ_closed` and `thirdOrderDemand_holds` (the probe verbatim) in UnitaryBundleLiftStatementAudit.lean or a new module; then (L3, since i  
  ↳ **verifier:** Under-claim, severity critical -> minor, category docstring-drift not under-claim-of-provability. `StatementAudit.ThirdOrderDemand` (UnitaryBundleLiftStatementAudit.lean:296) has been a theorem since s896: `HolonomyIdentification.thirdOrderDemand_holds` (:491,
- **U38__audit-001** [major, conf 95, L1] `PhysProof/Geometry/FiberBundle/PrincipalBundle.lean:56-61 (Implementation notes), :150-160 (NAR` · **confirmed** / novel / fix_ok  
  The module Implementation-notes docstring and the NARRATIVE block both state that `PrincipalBundle` carries a local-triviality axiom ('...plus local triviality axiom'; '...a free t  
  ↳ evidence: grep of the structure body: `sed -n '168,192p' PhysProof/Geometry/FiberBundle/PrincipalBundle.lean` lists exactly the seven fields above and no trivialization/covering field. Local triviality lives in  
  ↳ fix: L1: correct the two prose blocks — replace 'plus local triviality axiom' / 'and local triviality' with an explicit statement that local triviality is NOT a field of `Prin  
  ↳ **verifier:** Same defect, one pointer improved: the correct in-tree referent for the missing field is `LocallyTrivialPrincipalBundle` (LocalTriviality.lean, s785), the structure that extends PrincipalBundle with an indexed open cover plus a chart per patch; `PrincipalBundl
- **U38__audit-004** [major, conf 90, L3] `PhysProof/Geometry/FiberBundle/UnitaryBundleLiftStatementAudit.lean:314 statement_audit_summary` · **confirmed** / novel / fix_ok  
  The audit's omnibus summary claims to package finding (1), 'the ∃F form is gameable', and instantiates it at `H := 1`. At H = 1 the conjunct `∃ F, ‖1 - (1 - ((1/2)^2)•F)‖ ≤ 1*(1/2)  
  ↳ evidence: Probe (PROBE C) in /tmp/.../agents/U38/probe1.lean: `example : ∃ F : Quaternion ℝ, ‖(1 : Quaternion ℝ) - (1 - (((1:ℝ)/2)^2) • F)‖ ≤ 1 * ((1:ℝ)/2)^3 := ⟨0, by norm_num⟩` elaborates — no appeal to the g  
  ↳ fix: L3 (Lean statement change to a published audit theorem): replace `(1 : Quaternion ℝ)` by a holonomy value that is not near 1 — `quatI` is already in scope and PROBE D sho  
  ↳ **verifier:** As filed, severity major -> minor. `statement_audit_summary`'s first conjunct (UnitaryBundleLiftStatementAudit.lean:315-316) is instantiated at H := 1, where it is discharged by F := 0 and exhibits none of the gameability it advertises. Replace `(1 : Quaternio
- **U38__audit-006** [major, conf 93, L1] `PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean:3336 quatSquare_exact_but_out_of_range (d` · **confirmed** / partially / fix_needs_change  
  The docstring's stated reason is false. It says 'this development's O(ε²) machinery has never been checked against a case where the answer is independently known, and the only cand  
  ↳ evidence: Probe /tmp/.../agents/U38/probe3.lean theorem `probe_rect_closed`, pure kernel (axioms: [propext, Classical.choice, Quot.sound]): rectHolonomy quatI quatJ ε ε = ⟨cos ε^4 + 2cos ε^2 sin ε^2 - sin ε^4,   
  ↳ fix: L1: land `rectHolonomy_quatI_quatJ_closed` (probe verbatim) and rewrite the s886 docstring to say what is actually true — the quarter-turn instance is out of the estimate  
  ↳ **verifier:** Confirmed stale/false stated reason, remedy corrected. UnitaryBundleLift.lean:3266-3281 and :3323-3335 still assert that the arc has exactly one exact answer and that the estimate and the exact value have never been in contact. Both were retired by road-002 U6
- **U38__audit-007** [major, conf 95, L1] `.sorry-db records for PhysProof/Geometry/FiberBundle/PrincipalBundle.lean:260 transition_cocycl` · **confirmed** / novel / fix_needs_change  
  Two of the four `.sorry-db` records for this module describe statements that are NOT the statements in the file, and in both cases the recorded version is the one the file's own do  
  ↳ evidence: python3 -c "import json;d=json.load(open('.sorry-db'));[print(r['decl_name'],'|',r['description']) for r in d['sorrys'] if 'PrincipalBundle' in r['file']]" prints the three descriptions above. Compare  
  ↳ fix: L1: rewrite the three `description` fields in `.sorry-db` to the statements actually in the file — the cocycle with `g_VW * g_UV`, the gauge-transformation function as `p  
  ↳ **verifier:** Confirmed on all three points; fix must be regeneration, not hand-editing. `.sorry-db` descriptions for PrincipalBundle.lean are stale docstring snapshots: transition_cocycle records the reversed cocycle order, determined_by_function records a G-valued functio

### U39__audit — 15 findings (5 major, 8 minor, 2 enhancement)

- **U39__audit-001** [major, conf 97, L1] `PhysProof/Interactive/Explore.lean:133-136,160-164 (comments on `#eval gapDetectorUnaryAST.leng` · **confirmed** / partially / fix_ok  
  The entry-point file states four times that the BF gap detector 'is exactly 95 instructions' and asserts the Kolmogorov bound 'K(hasGap) <= 95'. The number 95 matches nothing in th  
  ↳ evidence: Probe (lake env lean, importing PhysProof.Interactive.Explore): `#eval gapDetectorUnaryAST.length` => 29; `#eval gapDetectorUnaryStr.length` => 102; `#eval gapDetectorUnaryStr` => ",-[[-]>>>>>+<<<<<]>  
  ↳ fix: Replace both blocks with the two numbers the artifact actually supports and say which measure each is: `gapDetectorUnaryAST.length = 29` (top-level AST nodes) and `gapDet  
  ↳ **verifier:** PhysProof/Interactive/Explore.lean:133-136 and 160-164 state four times that the BF gap detector 'is exactly 95 instructions' with 'Expected: 95' and assert 'K(hasGap) <= 95'. Live measures: gapDetectorUnaryAST.length = 29 (top-level AST nodes), gapDetectorUna
- **U39__audit-003** [major, conf 96, L1] `PhysProof/Interactive/Explore.lean:171-180 (`xorRule`, `xorCA`)` · **confirmed** / novel / fix_ok  
  `xorRule` is named for XOR and commented '-- Define a simple XOR rule (Rule 90 analog)', but it computes neither XOR nor Rule 90. Its value is `fun l c r => !c && (l || r)` — an OR  
  ↳ evidence: Probe over an exact copy of the private definition (lines 172-176): `example : ¬ (∀ l c r, xorRule' l c r = xor l r) := by decide` — accepted (so the XOR claim is refuted in the kernel); `example : ∀   
  ↳ fix: Either (a) rename to what it computes — `neighbourOrRule` / `orRule_centreGated` — and drop the 'Rule 90 analog' comment; or (b) keep the name and fix the body to Rule 90  
  ↳ **verifier:** Same defect, severity minor (not major): xorRule is private to Explore.lean, no declaration consumes it, and no theorem is affected -- the cost is a mislabelled demonstration in the entry-point file, not an unsound proof. Everything else as reported; the Cellu
- **U39__audit-005** [major, conf 96, L1] `PhysProof/Interactive/Explore.lean:313-321 (Part 4 header)` · **confirmed** / partially / fix_needs_change  
  Part 4 hardcodes a sorry-frontier census that is stale in every figure: '24 open sorry tokens as of session 738 (682 provenance-verified closed)' and '8 permanent admissions (statu  
  ↳ evidence: `.sorry-db`: Counter of statuses = {'done': 822, 'permanent': 26, 'open': 7, 'orphaned': 1}. `.proof-kind-summary.json`: headline_done 657, open 7, stuck 0, other 26. CLAUDE.md 'Current Project State'  
  ↳ fix: Replace the hardcoded figures with a pointer plus AUTO-STATE markers, e.g. 'The sorry frontier — <!-- AUTO-STATE:sorry-tokens -->33<!-- /AUTO-STATE:sorry-tokens --> token  
  ↳ **verifier:** PhysProof/Interactive/Explore.lean:313-321 hardcodes '24 open sorry tokens as of session 738 (682 provenance-verified closed)' and '8 permanent admissions (status: stuck...)'. Live: 7 open + 26 permanent = 33 sorry tokens in source; headline done 656 per .proo
- **U39__audit-006** [major, conf 95, L1] `PhysProof/Interactive/Explore.lean:327-331 (Part 4, the 'attackable' list)` · **confirmed** / partially / fix_ok  
  The list of '8 attackable `_unconditional` companions' is wrong in six of its eight entries, and two of the errors invert the project's honesty policy: it invites attack on two per  
  ↳ evidence: `.sorry-db` records for PhysProof/Foundations/Metatheory/SheafOfSorries.lean: H0_global_sections_unconditional (line 210) status=done, H1_cech_blocked_unconditional (313) status=done, H2_cech_cornucop  
  ↳ fix: Replace the enumerated list with the live 7 names above (or, better, stop enumerating: point at `make sorry-stats` / `.sorry-db` and keep only the two-halves TAXONOMY, wh  
  ↳ **verifier:** As reported, plus: the replacement text must not describe latticeGapSurvivesContinuumLimit_unconditional (LatticeLimit.lean:198) and uv_stability (RenormalizationGroup.lean:403) as build-queue items -- both carry the 'statement-bug' tag in .sorry-db and are bl
- **U39__audit-007** [major, conf 94, L1] `PhysProof/Interactive/Explore.lean:310-311 (`#check @PhysProof.yang_mills_existence_and_mass_ga` · **confirmed** / novel / fix_needs_change  
  The one-line gloss under the Clay-problem #check reads '-- The central claim: Yang-Mills theory exists with a mass gap'. The theorem's statement takes `qft.isNontrivial`, `0 < Delt  
  ↳ evidence: Probe `#check @PhysProof.yang_mills_existence_and_mass_gap` prints: `... qft.isNontrivial -> forall (D : R), 0 < D -> qft.hasMassGap D -> qft.hasClassicalLimit classicalAction eulerLagrangeOp -> exist  
  ↳ fix: Rewrite the gloss to state what the type says: '-- Conditional form: GIVEN a nontrivial Yang-Mills Wightman theory with a mass gap and the right classical limit, such a t  
  ↳ **verifier:** Severity minor. Explore.lean:310-311's gloss '-- The central claim: Yang-Mills theory exists with a mass gap' understates that the exhibited theorem takes the mass gap as a hypothesis (proof_kind 'specified' in .sorry-db), though the section header at :302 doe

### U40__audit — 19 findings (2 major, 14 minor, 3 enhancement)

- **U40__audit-001** [major, conf 97, L1] `PhysProof/Mathlib/HilbertTensorProduct.lean:9 (@dashboard relevance), :42-60 (## Status), :64 (` · **confirmed** / novel / fix_ok  
  The module's Status section and its @dashboard `relevance` field narrate two OPEN sorrys at `FockSpace.lean:1418` (`BosonNParticleSpace.instCompleteSpace`) and `FockSpace.lean:2113  
  ↳ evidence: grep -n sorry PhysProof/Physics/QFT/FreeField/FockSpace.lean -> no proof-term sorry; line 115 'The file contains ZERO `sorry` tokens'; lines 1514-1517 and 2324-2327: 'Session 329 Commit 3: the orphan   
  ↳ fix: Rewrite the '## Status' section and the @dashboard `desc`/`relevance` to the landed state: 'Consumed by FockSpace.lean:1553 (`BosonNParticleSpace`) and :2356 (`FermionNPa  
  ↳ **verifier:** Severity 'major' upheld for the dashboard-rendered `relevance` field (it publishes two nonexistent open sorrys). Two additions the finder missed: (a) the same paragraph's claim that the refactor is 'a future refactor' is contradicted in-repo by FockSpace.lean:
- **U40__audit-002** [major, conf 95, L1] `PhysProof/Mathlib/SchurHadamard.lean:15 (@dashboard relevance) and :29 (NARRATIVE)` · **confirmed** / novel / fix_ok  
  The NARRATIVE states the Schur product theorem 'is needed inline so that the PermanentPosSemidef module can reduce the permanent bound to a tensor-of-PSD-matrices argument.' That i  
  ↳ evidence: grep -rn 'Mathlib.SchurHadamard' --include='*.lean' PhysProof/ -> no hits outside the file itself; PhysProof.lean:446 is the only import. grep -rn 'PosSemidef.hadamard|PosDef.hadamard|dotProduct_hadam  
  ↳ fix: Correct the NARRATIVE and @dashboard `relevance` to the truth: 'zero in-repo consumers today; kept as a pinned verbatim backport of Mathlib PR #37297 so the Schur product  
  ↳ **verifier:** Confirmed as stated. Worth adding to the fix: JOURNAL/session-219.md:109-113 is the provenance ('Path: backport ~70 lines of PR #37297 + build permanent_nonneg_of_posSemidef') -- the sentence records an abandoned plan, not a fabrication, and the corrected narr

### U41__audit — 28 findings (12 major, 12 minor, 4 enhancement)

- **U41__audit-001** [major, conf 92, L3] `PhysProof/Physics/Quantum/WheelerDeWitt.lean:197-201, 207-208, 220-221, 240-244 (WdwVsStoneHold` · **confirmed** / already_handled / fix_needs_change  
  The three 'conceptual bridge' theorems wdw_vs_stone, page_wootters_mechanism and hartle_hawking_no_boundary state NOTHING. Each target is declared `opaque X : Prop` — a constant of  
  ↳ evidence: Probe /tmp/.../agents/U41/p3.lean: `#print WdwVsStoneHolds` -> `opaque PhysProof.WheelerDeWitt.WdwVsStoneHolds : Prop` (no body). `#print axioms wdw_vs_stone` -> `[WdwVsStoneHolds.placeholder]`; same   
  ↳ fix: Replace each `opaque X : Prop` with a stated `def X : Prop := <real proposition>` over objects the file already has (e.g. for WdwVsStone: `∀ (w : WheelerDeWittEquation),   
  ↳ **verifier:** Severity minor (known tracked debt, correctly bucketed in three registries and surfaced by the axiom-discharge detector), not major. If pursued, the change ripples to MathLibDebt.lean:1330-1340, .axiom-stratification.json, .sorry-db proof_kind, and the auto-ge
- **U41__audit-003** [major, conf 93, L3] `PhysProof/Physics/Quantum/WheelerDeWitt.lean:145-171 (structure WheelerDeWittEquation, field `n` · **confirmed** / novel / fix_ok  
  The structure named to carry 'real mathematical content' (docstring line 140-144) is inhabited by the identically-zero wave function: Ψ ≡ 0 satisfies hamiltonianConstraint (const i  
  ↳ evidence: Probe /tmp/.../agents/U41/p3.lean constructs `zeroWDW : WheelerDeWittEquation` with waveFunction := fun _ => 0, model := ⟨1,1⟩; all three proof fields close by `differentiableAt_const` / `simp`. `#pri  
  ↳ fix: Strengthen the `normalizable` field to carry the physical content, e.g. `normalizable : MeasureTheory.IntegrableOn (fun a => ‖waveFunction a‖^2) (Set.Ioi 0) volume ∧ 0 <   
  ↳ **verifier:** Severity minor rather than major: `WheelerDeWittEquation` has zero consumers repo-wide (grep over PhysProof/ finds it only in its own file) and no theorem in the repo quantifies over it, so nothing downstream is weakened today -- this is a latent name-asserts-
- **U41__audit-007** [major, conf 94, L3] `PhysProof/Physics/QFT/Renormalization/EpsteinGlaser.lean:143-157 `def causallyPrecedes`` · **confirmed** / novel / fix_needs_change  
  Two declarations named `causallyPrecedes` live in the SAME namespace `PhysProof` with OPPOSITE orientations. EpsteinGlaser.lean:155 defines `causallyPrecedes x y` as `(x-y) 0 ≥ 0 ∧  
  ↳ evidence: Probe /tmp/.../agents/U41/p2.lean: `example : PhysProof.causallyPrecedes ![1,0,0,0] ![0,0,0,0] := by refine ⟨by norm_num, ?_⟩; simp` — accepted, so the point at t=+1 'causally precedes' the origin at   
  ↳ fix: Pick ONE orientation and state it in both files. Recommended: keep CausalStructure.lean's ('x precedes y' = x in the past of y, matching the ≤ reading and the Haag-Kastle  
  ↳ **verifier:** PhysProof/Physics/QFT/Axioms/MinkowskiCausal.lean:148 (landed s793, commit b05d27760) defines `MinkowskiPrecedes x y := x 0 <= y 0 and lorentzInner (y-x) (y-x) <= 0` -- the CausalStructure orientation, on the same carrier `Fin 4 -> R`. I proved in the kernel (
- **U41__audit-008** [major, conf 93, L2] `PhysProof/Physics/QFT/Renormalization/EpsteinGlaser.lean:141 `namespace PhysProof` + :155 `def ` · **confirmed** / novel / fix_needs_change  
  EpsteinGlaser declares its concrete Minkowski relation as the top-level constant `PhysProof.causallyPrecedes`, which SHADOWS the `export HasCausalOrder (causallyPrecedes)` alias in  
  ↳ evidence: Probe /tmp/.../agents/U41/p2.lean, both modules imported: `#check @PhysProof.causallyPrecedes` prints `(Fin 4 → ℝ) → (Fin 4 → ℝ) → Prop`; and `variable {α} [PhysProof.HasCausalOrder α] #check (PhysPro  
  ↳ fix: Move the EpsteinGlaser geometry into `namespace PhysProof.EpsteinGlaser` (the file's other decls too — scalingDegree, timeOrderedProduct, distribution_extension_exists ar  
  ↳ **verifier:** The proposed fix's centrepiece is already landed and must not be re-built: `instance : HasCausalOrder (Fin 4 -> R)` EXISTS at PhysProof/Physics/QFT/Axioms/MinkowskiCausal.lean:188, with `refl := minkowskiPrecedes_refl` (:153) and `trans := minkowskiPrecedes_tr
- **U41__audit-009** [major, conf 95, L3] `PhysProof/Physics/QFT/Renormalization/EpsteinGlaser.lean:330-336 `theorem timeOrderedProduct_ca` · **confirmed** / partially / fix_ok  
  The `_unconditional` companion that is supposed to carry the genuine Bogoliubov content quantifies over spacetime points x y and assumes `causallyPrecedes x y`, but the conclusion   
  ↳ evidence: Probe /tmp/.../agents/U41/p2.lean: the SAME witness (T₁ := eval at 0, T₂ := eval at (0,0)) proves (a) the version with the causal hypothesis DELETED and (b) the version with `causallyPrecedes x y` rep  
  ↳ fix: Restate so the points are load-bearing, e.g. `∀ (f₁ f₂ : (Fin 4 → ℝ) → ℝ) (x y : Fin 4 → ℝ), causallyPrecedes y x → tsupport f₁ ⊆ ball x 1 → tsupport f₂ ⊆ ball y 1 → T₂ (  
  ↳ **verifier:** Sequencing note: the restatement must fix the orientation question of finding 007 first, or it will bake EpsteinGlaser's reversed `causallyPrecedes` into a newly-strengthened public claim. Prefer `MinkowskiPrecedes x y` (MinkowskiCausal.lean:148) in the restat
- **U41__audit-010** [major, conf 88, L3] `PhysProof/Physics/QFT/Renormalization/EpsteinGlaser.lean:189-192 `noncomputable def scalingDegr` · **confirmed** / novel / fix_ok  
  The Steinmann scaling degree is defined as `sInf {ω : ℕ | ...}` — an infimum in ℕ over a set that can be EMPTY, and `Nat.sInf ∅ = 0`. For a distribution whose singularity beats eve  
  ↳ evidence: Source: `sInf {ω : ℕ | ∀ x, Tendsto (fun t => t ^ (ω:ℝ) * T (t • x)) (nhdsWithin 0 (Ioi 0)) (nhds 0)}`. Probe /tmp/.../agents/U41/p2.lean: `example : sInf (∅ : Set ℕ) = 0 := Nat.sInf_empty` accepted,   
  ↳ fix: Return `ℕ∞` (or `EReal`) so that 'no ω works' maps to ⊤ rather than 0: `noncomputable def scalingDegree (T : ...) : ℕ∞ := sInf {(ω : ℕ∞) | ...}`; and move the argument ty  
  ↳ **verifier:** Two caveats on the fix. (1) 'zero consumers, so the change is free' is not quite right: EpsteinGlaser.lean:368 carries `assert_no_sorry scalingDegree` and .sorry-db has a `def scalingDegree` record at line 189 (proof_kind genuine, blocked_by [tempered_dist, wi
- **U41__audit-012** [major, conf 85, L3] `.sorry-db records for PhysProof/Physics/QFT/Renormalization/EpsteinGlaser.lean:203 `distributio` · **confirmed** / partially / fix_needs_change  
  Both records carry `proof_kind: "genuine"` while their own evidence says otherwise. The line-285 record's own attempt note reads: 'trivial witness T := T; agreement holds uniformly  
  ↳ evidence: python3 read of .sorry-db (records quoted above). python3 read of .inhabitation-only.json: 'timeOrderedProduct' present, 'distribution_extension' absent. PROTOCOLS.md defines inhabitation-only as 'Con  
  ↳ fix: Add `PhysProof.distribution_extension_exists_unconditional` and `PhysProof.distribution_extension_exists` to `.inhabitation-only.json` (s858 Bucket C form) and set proof_  
  ↳ **verifier:** Split the fix. `distribution_extension_exists_unconditional` is a clear Bucket C entry (its own DB note is the evidence) -- file it under the prop-2026-08-26-001 D3 authority with that quote as the reason. `distribution_extension_exists` is a different animal:
- **U41__audit-014** [major, conf 90, L1] `PhysProof/Physics/QFT/TwoDimensional/YangMills2D.lean:152-161 (section doc), :174 `quadraticCas` · **confirmed** / novel / fix_ok  
  Everything named `_SU2` is indexed by `j : ℕ`, i.e. INTEGER spins only. The irreducible representations of SU(2) are labelled by half-integers j = 0, 1/2, 1, 3/2, …; the integer-sp  
  ↳ evidence: YangMills2D.lean:174 `def quadraticCasimir_SU2 (j : ℕ) : ℝ := j * (j + 1)`; :211 `def repDim_SU2 (j : ℕ) : ℕ := 2 * j + 1`; :400-406 the tsum is over `j : ℕ`. Standard normalisation check against the   
  ↳ fix: L1 half: replace the 'for simplicity' sentence at lines 154-156 with the real reason — 'j ranges over integer spins, i.e. the zero-N-ality sector of SU(2) (equivalently t  
  ↳ **verifier:** Two scope corrections. (1) The file DOES disclose the restriction at :154-156 ('For simplicity we work with integer spins'), which the finder cites -- so the defect is the stated REASON and the naming, not concealment; keep that framing in the commit message. 
- **U41__audit-015** [major, conf 88, L3] `PhysProof/Physics/QFT/TwoDimensional/YangMills2D.lean:52-60 (module doc 'Role in PhysProof') an` · **confirmed** / partially / fix_needs_change  
  The module presents itself as 'the exact solution' of 2D Yang-Mills and as 'a validation target for the constructive QFT pipeline', concluding 'the exact solvability means we can p  
  ↳ evidence: grep of the file: no `Matrix`, no `LieAlgebra`, no `Module.End`, no `spectrum`, no `SU`; `massGap_2D_SUN` takes `(g : ℝ) (N : ℕ)` and returns `g ^ 2 * N / 2`. `grep -c _unconditional YangMills2D.lean`  
  ↳ fix: Add the missing companion, e.g. `theorem massGap_2D_SU2_is_spectral_gap_unconditional : ∃ (H : (Fin 2 → ℂ) →L[ℂ] (Fin 2 → ℂ)) ... , sInf (spectrum ℂ H \ {0}) = massGap_2D  
  ↳ **verifier:** The proposed companion is on the wrong space: `exists (H : (Fin 2 -> C) ->L[C] (Fin 2 -> C)), sInf (spectrum C H \ {0}) = massGap_2D_SU2 g` puts the 2D YM transfer operator on C^2, whereas it acts on class functions in L^2(G, Haar) -- a C^2 witness would be a 
- **U41__audit-016** [major, conf 93, L3] `.sorry-db records claiming file PhysProof/Physics/QFT/TwoDimensional/YangMills2D.lean lines 172` · **confirmed** / partially / fix_needs_change  
  Six .sorry-db records for this file are marked `status: "done"` for declarations that have NEVER existed in any .lean file in the repository's entire git history: `quadraticCasimir  
  ↳ evidence: `git log --oneline -S '<name>' --all -- '*.lean' | wc -l` returns 0 for wilson_loop_decays, large_N_phase_transition_2d, quadraticCasimir_trivial, partitionFunction2D_pos, quadraticCasimir_nonneg. `gr  
  ↳ fix: Delete the six records (or reclassify provenance to a distinct `never-existed` value) and audit `.sorry-db` repo-wide for the same signature: `provenance == "vanished" an  
  ↳ **verifier:** All six records carry proof_kind 'stale' as well as provenance 'vanished', and the stale/vanished class is ALREADY excluded from the live headline -- CLAUDE.md prints 'Done: 657' next to 'Done (historical): 819 -- 142 excluded as stale: 115 vanished, 23 missin
- **U41__audit-024** [major, conf 92, L3] `PhysProof/Physics/QFT/Renormalization/EpsteinGlaser.lean:224-233 (timeOrderedProduct docstring)` · **confirmed** / partially / fix_needs_change  
  The file's central excuse is out of date. It says the stub 'should replace this stub once the tempered-distribution-valued type is available' (line 228-230), 'A future refactoring   
  ↳ evidence: `.lake/packages/mathlib` HEAD = 0c154d6710, 2026-04-04 (v4.30.0-rc1 pin). `git log --diff-filter=A -- Mathlib/Analysis/Distribution/TemperedDistribution.lean` -> 993928be2c, 2025-12-12, 'feat(Analysis  
  ↳ fix: Drop `tempered_dist` from the five .sorry-db `blocked_by` lists and rewrite the deferral notes to say what is actually missing (Hörmander's extension theorem and the Bogo  
  ↳ **verifier:** 'One import plus a restatement' understates the move. Mathlib's `TemperedDistribution E F` unfolds to `S(E, C) ->L_pt[C] F` -- complex-valued test functions, pointwise-convergence topology (the file's own comment explains it is not the strong topology and is n
- **U41__audit-027** [major, conf 97, L1] `PhysProof/Physics/QFT/Renormalization/EpsteinGlaser.lean:87-128 (REFERENCES block)` · **confirmed** / partially / fix_ok  
  The REFERENCES block carries auto-enriched scholarly metadata that resolves to the WRONG papers, including three separate Epstein-Barr VIROLOGY hits attached to Epstein & Glaser's   
  ↳ evidence: Crossref API lookups (2026-09-06): api.crossref.org/works/10.1016/s0042-6822(73)81008-6 -> 'Synthesis of Epstein-Barr virus antigens and DNA in activated burkitt somatic cell hybrids', Ronald Glaser,   
  ↳ fix: Apply the s647 treatment: strip url/doi/cited_by from the five bad entries and keep only the bibliographic text. The correct anchors are: Epstein & Glaser, Ann. Inst. H.   
  ↳ **verifier:** Widen the sweep with a number: `grep -rln scholar.google.com --include=*.lean PhysProof/` returns 18 files (Semigroup, GapCorrectness, PVMBridge, HodgeStar, Curvature, SpectralMeasure, LatticeGaugeTheory, EpsteinGlaser, StonesTheorem, MassGapFromLattice, BandG

### U42__audit — 19 findings (9 major, 8 minor, 2 enhancement)

- **U42__audit-001** [major, conf 93, L3] `PhysProof/Physics/Classical/YangMillsClassical.lean:217-228 (class YMGaugeGroup, field isSimple` · **confirmed** / novel / fix_ok  
  `YMGaugeGroup` declares `isSimple : IsSimpleGroup G` — Mathlib's ABSTRACT-group simplicity (every normal subgroup is bot or top). This is FALSE for SU(2), SU(3), Spin(10), E8 and e  
  ↳ evidence: grep: `PhysProof/Physics/Classical/YangMillsClassical.lean:223:  isSimple : IsSimpleGroup G` is the ONLY use of `IsSimpleGroup` in PhysProof/. The project's own peer class deliberately avoids it: `Phy  
  ↳ fix: Replace field `isSimple : IsSimpleGroup G` with the Lie-group simplicity already used by the sibling class, i.e. either (a) make `YMGaugeGroup` extend / be defeq to `Comp  
  ↳ **verifier:** Confirmed as stated. Two calibrations. (1) SEVERITY: the class is entirely dead -- zero instances, one dead consumer -- so no proof in the tree is corrupted; the live harm is the false docstring ('Examples: SU(2), SU(3) ... The Yang-Mills mass gap problem is s
- **U42__audit-002** [major, conf 95, L3] `PhysProof/Physics/Classical/YangMillsClassical.lean:519-522 (theorem yangMillsAction_gauge_inva` · **confirmed** / novel / fix_ok  
  The headline gauge-invariance theorem carries a hypothesis `hAdDeriv : forall x mu v, fderiv (fun y => Ad(gauge y) v) x (e_mu) = bracket (gaugeDeriv x mu) (Ad (gauge x) v)` that is  
  ↳ evidence: Sign derivation: Ad(g)v = g v g^-1; d_mu(g v g^-1) = (d_mu g)g^-1 * Ad(g)v - Ad(g)v * (d_mu g)g^-1 = [(d_mu g)g^-1, Ad(g)v] = [-omega_mu, Ad(g)v] = -[omega_mu, Ad(g)v]. hAdDerivA (lines 528-531) has t  
  ↳ fix: Delete the `hAdDeriv` binder from `yangMillsAction_gauge_invariant`. This is a strict STRENGTHENING (same conclusion, fewer hypotheses) and it removes the hidden restrict  
  ↳ **verifier:** Confirmed on (a) dead binder and (b) wrong sign. ONE OVER-CLAIM to strike: the degeneracy argument ('2*[omega_mu, Ad(g)A_nu] = 0 for every x, so only global gauge transformations qualify, so the headline theorem is near-vacuous') does NOT follow from the state
- **U42__audit-003** [major, conf 97, L1] `PhysProof/Physics/Classical/Maxwell.lean:44` · **confirmed** / novel / fix_ok  
  The module header's 'Main definitions' list advertises `isU1YangMills : Maxwell is U(1) Yang-Mills (isomorphism)`. No such declaration exists anywhere in the repository — the file'  
  ↳ evidence: `grep -rn 'isU1YangMills' .` returns exactly one live-source hit, the docstring line itself (PhysProof/Physics/Classical/Maxwell.lean:44); every other hit is a copy of the same docstring cached inside  
  ↳ fix: Replace the bullet with the declarations that exist: '- `electromagneticTensor_eq_fieldStrength` : F_EM = F_YM for the U(1) bracket' and '- `maxwellAction_eq_yangMills` :  
  ↳ **verifier:** Confirmed as stated, no change. The 'isomorphism' word is the over-claim half and matters: the two proved statements are an equality of curvatures and an equality of action VALUES at a fixed normalisation, not an isomorphism of theories. L1 and the proposed re
- **U42__audit-004** [major, conf 92, L1] `PhysProof/Physics/Classical/YangMillsClassical.lean:294-296 (docstring of yangMillsAction)` · **confirmed** / novel / fix_needs_change  
  The `yangMillsAction` docstring asserts: 'The overall sign convention gives S[A] >= 0 for compact gauge groups (where kappa is negative definite), ensuring a positive-definite ener  
  ↳ evidence: Kernel-checked counterexample, /tmp/.../agents/U42/probe3.lean (compiles clean). With gAlg = R, a negative-definite kappa(a,b) = -(a*b), and the EXACT prefactor and index contraction of `yangMillsActi  
  ↳ fix: Rewrite the sentence to the truth: the Lorentzian action is indefinite (S = (1/2g^2) * int (E^2 - B^2)-type); positivity of the energy is a property of the Hamiltonian /   
  ↳ **verifier:** Defect CONFIRMED; the proposed REPLACEMENT TEXT installs a new sign error and must be changed. The finder writes 'S = (1/2g^2) * int (E^2 - B^2)-type'. Under this file's own conventions -- prefactor -(1/(2g^2)) and kappa negative definite -- my probe gives +1 
- **U42__audit-005** [major, conf 88, L3] `PhysProof/Physics/Classical/YangMillsClassical.lean:561-569 (def isYangMillsSolution)` · **confirmed** / novel / fix_ok  
  `isYangMillsSolution` is documented as 'A connection A satisfies the Yang-Mills equations iff D_A star F_A = 0', but the body is `forall x nu, (sum over mu, covariantDerivative bra  
  ↳ evidence: sed -n '561,569p' PhysProof/Physics/Classical/YangMillsClassical.lean shows no `minkowskiMetric` in the body; `grep -n minkowskiMetric PhysProof/Physics/Classical/YangMillsClassical.lean` hits only in  
  ↳ fix: Insert the metric contraction, mirroring `isMaxwellSolution`: `forall x nu, (sum mu, sum alpha, minkowskiMetric mu alpha * covariantDerivative bracket A (fun y => fieldSt  
  ↳ **verifier:** Confirmed. Two notes on the fix, neither fatal. (1) The replacement contracts F_{nu alpha} where the current body contracts F_{mu nu}; since F is antisymmetric that flips an overall sign, which is harmless against `= 0` but means the accompanying docstring mus
- **U42__audit-006** [major, conf 93, L3] `PhysProof/Physics/Classical/Noether.lean:450-489 (rotation_symmetry_implies_angular_momentum_co` · **confirmed** / novel / fix_needs_change  
  The theorem named `rotation_symmetry_implies_angular_momentum_conservation` never uses rotation symmetry. Its rotational-invariance hypothesis `_hInvar` (SO(n)-invariance of L, lin  
  ↳ evidence: sed -n '450,490p' PhysProof/Physics/Classical/Noether.lean: binders `_hInvar` (finite-rotation invariance) and `_hL` are underscore-prefixed and never referenced in the ~140-line proof body (grep for   
  ↳ fix: Close the gap rather than rename: prove `hInfInvar` FROM `_hInvar` by differentiating L(exp(s*xi)*q, exp(s*xi)*v) at s = 0, using Mathlib's `Matrix.exp` (`Matrix.exp_tran  
  ↳ **verifier:** Defect CONFIRMED, with one framing correction and one fix correction. FRAMING: the Lean statement itself is not false or vacuous -- assuming hInfInvar instead of deriving it makes the theorem MORE general in its hypotheses; the defect is precisely that a reade
- **U42__audit-007** [major, conf 95, L2] `PhysProof/Physics/Classical/Noether.lean:167-193 (structure ActionSymmetry) and :227 (noether_c` · **confirmed** / novel / fix_ok  
  `ActionSymmetry` is never constructed anywhere in the repository, so `noether_conservation` — the module's declared main theorem — has never been instantiated at a single symmetry.  
  ↳ evidence: `grep -rn 'ActionSymmetry' --include=*.lean PhysProof/` returns exactly three lines, all in Noether.lean: the `structure` at 167, the `NoetherCharge` binder at 210, and the `noether_conservation` bind  
  ↳ fix: (a) Build the missing witness and route one instance through the theorem: define `translationSymmetry (L) (hInvar : forall a x v, L.toFun (x+a) v = L.toFun x v) : ActionS  
  ↳ **verifier:** Confirmed; one evidence correction. `noether_conservation` is not quite zero-referenced: PhysProof/Interactive/Explore.lean:264 carries `#check @PhysProof.noether_conservation`. That is a type display, not an instantiation, so the conclusion stands unchanged -
- **U42__audit-012** [major, conf 90, L2] `PhysProof/Physics/Classical/YangMillsClassical.lean:308 (yangMillsAction) vs PhysProof/Targets/` · **confirmed** / novel / fix_needs_change  
  Two Yang-Mills actions are defined over the SAME `GaugeField` / `fieldStrength` objects from this unit, with different signatures, different prefactors and no bridge theorem: the u  
  ↳ evidence: `grep -rn 'yangMillsAction\b' --include=*.lean .` shows the Lorentzian action used only inside the unit (Maxwell.lean:238 bridge) and never by Targets/. MassGapFromOS.lean:161 imports YangMillsClassic  
  ↳ fix: Land a normalisation/Wick bridge in the unit: `theorem yangMillsAction_eq_neg_euclidean_of_metricSignature` relating the two contractions, or at minimum `theorem yangMill  
  ↳ **verifier:** Both halves confirmed, but the fix's stated MECHANISM for the prefactor gap is wrong and would mislead whoever writes the bridge. The finder says 'the 1/2 vs 1/4 gap is exactly the double-counting of the antisymmetric (mu,nu) pair'. It is not: BOTH definitions
- **U42__audit-019** [major, conf 88, L3] `.sorry-db records for PhysProof/Physics/Classical/ (28 records; 6 with kind=def)` · **confirmed** / novel / fix_ok  
  Six of this unit's 28 `.sorry-db` records are `kind: def` yet carry `status: done` and `proof_kind: genuine`, so they feed the project's headline 'done / genuine' count as if they   
  ↳ evidence: python3 over .sorry-db: for the unit, `kind=def status=done proof_kind=genuine sorry_count=0` on exactly isHamiltonFlow, isEulerLagrange, maxwellAction, NoetherCharge, ymLieAlgebra, yangMillsAction. P  
  ↳ fix: Add a seventh, non-proof bucket (or a `definition` kind exclusion) to `scripts/classify-proof-kind.py` so `kind in {'def','structure'}` records are reported separately an  
  ↳ **verifier:** Confirmed, with the numbers corrected upward and one design constraint the fix must respect. (1) The unit has SEVEN such records, not six -- the finder missed `def gaugeTransform`; the full list is isHamiltonFlow, isEulerLagrange, maxwellAction, NoetherCharge,

### U43__audit — 20 findings (7 major, 10 minor, 3 enhancement)

- **U43__audit-001** [major, conf 97, L1] `PhysProof/Physics/CondensedMatter/BandGap.lean:11, :43, :166-170 (+ dashboard/src/html/glossary` · **confirmed** / novel / fix_ok  
  Three narration surfaces in BandGap.lean, plus the live dashboard glossary, name `band_gap_it_from_bit` as an existing, proved, guard-protected declaration of the file. No such dec  
  ↳ evidence: grep -rn 'band_gap_it_from_bit': BandGap.lean:11 (@dashboard diffRationale 'All 6 declarations proved: ssh_has_band_gap, silicon_has_band_gap, band_gap_it_from_bit, ...'), BandGap.lean:43 ('* `PhysPro  
  ↳ fix: Correct all four surfaces to name the five real guarded declarations and describe the ItFromBit link as an unnamed `example` forwarding to `it_from_bit_bridge`. Better st  
  ↳ **verifier:** Confirmed as stated. Precision: three of the four surfaces name a non-existent constant (BandGap.lean:11, :43, glossary.js:1218); the fourth (BandGap.lean:166-170) only mis-describes an anonymous `example` as a 'theorem'. Fix is L1 on the three Lean surfaces; 
- **U43__audit-002** [major, conf 99, L1] `PhysProof/Physics/CondensedMatter/CrystalLattice.lean:241-246 (theorem BravaisLattice.reciproca` · **confirmed** / novel / fix_ok  
  The docstring of a PROVED, kernel-checked, assert_no_sorry-guarded theorem still narrates it as an open sorry: '**Duality spec for the reciprocal basis (open target):** ... until i  
  ↳ evidence: CrystalLattice.lean:247-316 is a complete tactic proof; CrystalLattice.lean:366 `assert_no_sorry BravaisLattice.reciprocalBasis_dual`. .sorry-db record: {"name": "theorem BravaisLattice.reciprocalBasi  
  ↳ fix: Rewrite the docstring head as '**Duality of the reciprocal basis (proved s649):** `<b_i, a_j> = 2*pi*delta_ij` ...' and drop the 'until it is proved / typed sorry' senten  
  ↳ **verifier:** Confirmed as stated, and the propagation is worse than the finding says: the stale text is the SOURCE of the .sorry-db description, which the briefing/celebration SVG generator renders as prose. Fix is L1 (docstring); the .sorry-db description refreshes automa
- **U43__audit-003** [major, conf 95, L1] `PhysProof/Physics/CondensedMatter/TightBinding.lean:328-347 (theorem TightBindingHamiltonian.ex` · **confirmed** / novel / fix_ok  
  The docstring asserts a property the statement does not carry: 'A genuine, multi-eigenvalue Hermitian (tight-binding) Hamiltonian H ... A strictly richer concrete witness than the   
  ↳ evidence: Lean probe (scratchpad/agents/U43/probe1.lean, exit 0): `def zeroTB (N) : TightBindingHamiltonian N := {hopping := fun _ _ => 0, onsite := fun _ => 0, hermitian := by simp}`; `example : (zeroTB 2).toM  
  ↳ fix: Two-line honest repair, no weakening: (a) rewrite the docstring to say what is proved - 'every tight-binding Hamiltonian, the zero one included, carries an unconditional   
  ↳ **verifier:** Confirmed, but severity should be MINOR, not major: the theorem is strictly STRONGER than the docstring's reading (universal over the class, including the degenerate member), so no false theorem and no weakened conclusion -- only prose asserting a property the
- **U43__audit-004** [major, conf 90, L1] `PhysProof/Physics/CondensedMatter/BandGap.lean:1062-1077 (theorem ssh_has_band_gap)` · **confirmed** / novel / fix_ok  
  The headline docstring says 'The gap closes only when t1 = t2 (the critical point), which is a quantum phase transition.' That is false of the formalized statement: the conclusion   
  ↳ evidence: Lean probe (scratchpad/agents/U43/probe1.lean, exit 0) establishes the two facts the proof consumes, at the supposedly gapless point: `example : (sshModel 2 1 1).toMatrix <0,_> <1,_> = (1:C)` and `exa  
  ↳ fix: L1 half: replace the 'gap closes only when t1 = t2' sentence with what is proved - 'for N >= 2 and t1 != t2 the Hamiltonian is nonzero and traceless, hence has a smallest  
  ↳ **verifier:** Confirmed. Two calibrations. (1) Severity MODERATE rather than major: the same docstring is partly self-correcting three lines later ('The gap Delta is existentially quantified rather than specified as 2|t1-t2| because the minimum positive eigenvalue ... depen
- **U43__audit-005** [major, conf 93, L3] `PhysProof/Physics/CondensedMatter/BCSGapRatio.lean:45-59 (module 'Precision note (honest)')` · **confirmed** / novel / fix_ok  
  The module docstring's stated reason for the loose band `[3, 252/65] ~ [3.00, 3.88]` is false: 'A tighter band would require an in-house higher-precision gamma enclosure (a higher   
  ↳ evidence: Lean probe scratchpad/agents/U43/probe2.lean (exit 0): `theorem gamma_lt : Real.eulerMascheroniConstant < 0.60815` and `theorem gamma_gt : (0.54564:R) < Real.eulerMascheroniConstant`, both closing via  
  ↳ fix: Land the sharpening: (1) add the two gamma bounds above (~10 LOC, verbatim from the probe); (2) convert them to `e^gamma` bounds - the lower `e^gamma > 1 + g + g^2/2 + g^  
  ↳ **verifier:** Confirmed, and the blast radius is one site larger than reported. The SAME false reason appears a second time at PhysProof/Validation/CondensedMatter/CondensedMatterBenchmarksTest.lean:288-292: 'Mathlib pins gamma_E only to (1/2, 2/3), capping the provable low
- **U43__audit-013** [major, conf 85, L1] `PhysProof/Physics/CondensedMatter/BandGap.lean:1041-1060 (HasBandGap), :1078 (ssh_has_band_gap)` · **confirmed** / partially / fix_ok  
  The milestone reuses `HasMassGap`, whose gap is measured FROM THE ORIGIN (`E((0,Delta)) = 0` and `E([Delta,inf)) != 0`, ClampedIntegral.lean:810-814), i.e. it presumes a Hamiltonia  
  ↳ evidence: HasMassGap def: ClampedIntegral.lean:810-814. Tracelessness: BandGap.lean:1023-1039 (`ssh_eigenvalues_sum_zero_C` / `ssh_eigenvalues_sum_zero`, proved for ALL t1 t2 and all N). Delta chosen: BandGap.l  
  ↳ fix: Do not weaken anything; make the convention explicit and provable. (a) Add to the `HasBandGap` docstring the sentence the file currently lacks: 'HasMassGap measures the g  
  ↳ **verifier:** Confirmed on the mathematics; severity should drop from major to MINOR, on two checks the finder did not run. (1) The file already discloses half of it: the `silicon_has_band_gap` witness-depth block (BandGap.lean:1130-1136) says outright 'the witness is `sshM
- **U43__audit-019** [major, conf 92, L1] `PhysProof/Physics/CondensedMatter/JosephsonRelation.lean:9 (@dashboard desc), :238-246 (josephs` · **confirmed** / novel / fix_ok  
  The 'exact quantum-metrology triangle' is presented as a tripwire on the CODATA literals - dashboard desc line 9: 'a 9th-digit drift in either SI literal breaks multiple proofs whi  
  ↳ evidence: Lean probe agents/U43/probe3.lean (both theorems typecheck, both #print axioms = [propext, Classical.choice, Quot.sound]): `theorem metrology_identity_is_literal_free (h e : R) (hh : h != 0) (he : e !  
  ↳ fix: L1 narration repair, and it makes the guard stronger by being accurate: state that the two identities are a CONSISTENCY lock between sibling definitions in this file (the  
  ↳ **verifier:** Confirmed, with the target sharpened and one over-reach trimmed. (a) The theorem docstring at :241-242 ('the two independently-defined constants are provably reciprocal, so a drift in either DEF breaks this identity') is ACCURATE as written -- I verified a dri

### U44__audit — 22 findings (6 major, 11 minor, 5 enhancement)

- **U44__audit-001** [major, conf 95, L3] `PhysProof/Physics/Cosmology/CyclicUniverse/BoltzmannEntropy.lean:104 structure Coarsegraining` · **confirmed** / already_handled / fix_needs_change  
  `Coarsegraining D m` carries only `herm` (Hermitian) and `complete` (Sum M a = 1). Nothing forces the M a to be PROJECTORS (no idempotency `M a * M a = M a`, no mutual orthogonalit  
  ↳ evidence: Kernel-checked probe /tmp/claude-1000/-home-mischa-projects-PhysProof/acb3d66c-5778-40c3-8a24-b89d8a33e7d2/scratchpad/agents/U44/p1.lean (compiles with NO errors and NO 'uses sorry' warnings): `badC :  
  ↳ fix: Add the missing fields to `Coarsegraining` (statement-strengthening, never weakening): `idem : forall a, C.M a * C.M a = C.M a` and `orth : forall a b, a != b -> C.M a *   
  ↳ **verifier:** minor / docstring-drift (was: major / name-asserts-unchecked-property). BoltzmannEntropy.lean:55 module header still asserts the projectors are 'idempotent', contradicting the structure docstring at :101 that s738 (e3ed76501) rewrote precisely to disclose that
- **U44__audit-002** [major, conf 93, L3] `PhysProof/Physics/Cosmology/CyclicUniverse/BoltzmannEntropy.lean:108 (field `dim`), :234 SQB_ze` · **confirmed** / novel / fix_needs_change  
  `dim : Fin m -> Nat` is a FREE function with no relation whatsoever to `M`. The docstring says `dim a = dim H_a`, but nothing ties it to `M a` (the true value is `trace (M a)` for   
  ↳ evidence: grep: the identifier `dim` appears in BoltzmannEntropy.lean only at the field declaration (108), in `SQB` (128, `Real.log (C.dim a)`), `log_dim_nonneg` (210), and the two `hdim` hypotheses -- never co  
  ↳ fix: Add the field `dim_eq : forall a, ((C.dim a : Nat) : ℂ) = Matrix.trace (C.M a)` (for a projector, rank = trace), or derive `dim` rather than storing it: `def Coarsegraini  
  ↳ **verifier:** minor / witness-depth (was: major). `Coarsegraining.dim` is a free `Fin m -> Nat` with no tie to `M`, so `hdim : C.dim a0 = 1` in SQB_zero_of_concentrated (BoltzmannEntropy.lean:251) and its FineTuning re-export (:102) certify nothing geometric: the Quantum-Pa
- **U44__audit-003** [major, conf 92, L3] `PhysProof/Physics/Cosmology/CyclicUniverse/CommensurabilityOrigin.lean:130-141 commensurable_de` · **confirmed** / partially / fix_needs_change  
  The theorem `commensurable_dense` is true, but the stated reason it is given -- 'at any finite energy resolution every spectrum IS commensurable to within that resolution', therefo  
  ↳ evidence: Kernel-checked probe /tmp/claude-1000/-home-mischa-projects-PhysProof/acb3d66c-5778-40c3-8a24-b89d8a33e7d2/scratchpad/agents/U44/p2.lean -- compiles with EXIT=0 and no output. It instantiates commensu  
  ↳ fix: L3 on the narration, L1 on the mathematics. (a) Add the honest companion theorem that quantifies what density actually buys: `theorem psi_approx_error (E E' : Fin D -> R)  
  ↳ **verifier:** major / stated-reason-incomplete (severity kept; category softened from 'false'). `commensurable_dense` (CommensurabilityOrigin.lean:142) is true, but the anti-fine-tuning reason attached to it in the Interpretation block (:138-141), the header (:59-68), the @
- **U44__audit-004** [major, conf 96, L1] `PhysProof/Physics/Cosmology/CyclicUniverse/CommensurabilityOrigin.lean:113-115 commensurable_im` · **confirmed** / novel / fix_ok  
  'Together with `no_period_of_irrational` this closes the dichotomy: exact periodicity <-> rational ratios' is FALSE. Both named theorems run in the SAME direction. `no_period_of_ir  
  ↳ evidence: Read the two statements. Periodicity.lean:184-189 `no_period_of_irrational ... (hper : psi a E T = psi a E 0) : False` -- hypothesis is periodicity, conclusion False. CommensurabilityOrigin.lean:116-1  
  ↳ fix: Prove the missing arrow rather than deleting the claim -- it is a genuinely reachable ~60 LOC lemma and it is the theorem this unit most wants (see finding 018): `theorem  
  ↳ **verifier:** minor / docstring-drift (severity major -> minor: no theorem is wrong and no published surface repeats it). CommensurabilityOrigin.lean:113-115 and header :69-70 claim `commensurable_imp_rational_ratios` plus `no_period_of_irrational` close 'exact periodicity 
- **U44__audit-005** [major, conf 90, L3] `PhysProof/Physics/Cosmology/CyclicUniverse/BoltzmannBrainBound.lean:121-132 quantum_cyclic_univ` · **confirmed** / already_handled / fix_needs_change  
  The unit's capstone is named `..._BB_safe` and its docstring calls conjunct (4) 'a non-degenerate Boltzmann-Brain-avoidance window ... so a period short enough to avoid Boltzmann-B  
  ↳ evidence: Read BoltzmannBrainBound.lean:121-132: the binders are `(C) (alpha) {E} {omega} (hcomm : Commensurable E omega)` and the fourth conjunct's proof term is the constant `bb_window_nonempty` (line 132), w  
  ↳ fix: Make conjunct (4) about the model. Two honest options, both ~20 LOC: (a) minimal -- replace the constant with `exists w : R, 0 < w AND (10:R)^10 <= period w AND period w   
  ↳ **verifier:** minor / padding-conjunct (severity major -> minor: known since 2026-06-11, disclosed in the capstone docstring, nothing false). BoltzmannBrainBound.lean:127's fourth conjunct is a closed numeral discharged by the nullary `bb_window_nonempty`, so `quantum_cycli
- **U44__audit-009** [major, conf 90, L3] `PhysProof/Physics/Cosmology/CyclicUniverse/Spectrum.lean:115 Commensurable; Periodicity.lean:14` · **partially** / already_handled / fix_needs_change  
  The unit formalizes the paper's condition on the ENERGIES; the paper states it on the energy DIFFERENCES. `Commensurable E omega := 0 < omega AND forall k, exists p : Z, E k = p *   
  ↳ evidence: Kernel-checked probe /tmp/claude-1000/-home-mischa-projects-PhysProof/acb3d66c-5778-40c3-8a24-b89d8a33e7d2/scratchpad/agents/U44/p4.lean (compiles; only unused-simp-arg linter warnings, no errors, no   
  ↳ fix: Add the differences-level layer alongside (do not replace) the current one, ~70 LOC, all reachable: (1) `def CommensurableDiff (E : Fin D -> R) (w : R) : Prop := 0 < w AN  
  ↳ **verifier:** minor / docstring-precision (was: major / statement-verification; the statement-verification claim is refuted). Periodicity.lean:53-56 and the @dashboard relevance state the necessity result without repeating the '(shifted)' qualifier that Spectrum.lean:112 an

### U45__audit — 19 findings (1 critical, 4 major, 11 minor, 3 enhancement)

- **U45__audit-004** [critical, conf 97, L3] `PhysProof/Physics/GUT/Spin10Model.lean:268-286  private axiom baez_huerta_commutative_axiom / t` · **confirmed** / novel / fix_ok  
  The 'crown jewel' Baez-Huerta commuting-diagram axiom `inclSU5_Spin10.comp inclSM = inclPS_Spin10.comp inclSM_PS` is FALSE for the objects it names. The two SM embeddings this repo  
  ↳ evidence: Two Lean probes, run as `lake env lean <probe>` against the live oleans (probe sources: /tmp/claude-1000/-home-mischa-projects-PhysProof/acb3d66c-5778-40c3-8a24-b89d8a33e7d2/scratchpad/agents/U45/prob  
  ↳ fix: Flip the U(1) exponents in `inclSM_PS_SU4` (PatiSalam.lean:187,190): `(alpha)^(1 : Z) . h` on the 3-block and `(alpha)^(-(3 : Z)) . 1` on the lepton entry. det is still (  
  ↳ **verifier:** Two corrections to framing, neither weakening the finding. (1) 'false axiom' overstates: the axiom is SATISFIABLE (trivial homomorphisms), so the environment is NOT inconsistent and no False is derivable -- what is refuted is the conjunction of the axiom with 
- **U45__audit-003** [major, conf 97, L1] `PhysProof/Physics/GUT/GeorgiGlashow.lean:95-108 (REFERENCES block); same DOI at StandardModelGr` · **confirmed** / novel / fix_ok  
  Every GUT REFERENCES block cites 'Baez & Huerta' (the source for the Z6 quotient, Theorem 1, Corollary 1, and the SU(5) embedding of Sec 3.1) with doi 10.2307/j.cttq955w.10. That D  
  ↳ evidence: crossref: GET https://api.crossref.org/works/10.2307/j.cttq955w.10 -> title 'The Strangest Numbers in String Theory', container-title 'The Best Writing on Mathematics 2012', authors John C. Baez and J  
  ↳ fix: Replace doi/url in all 16 REFERENCES lines with `doi: 10.1090/S0273-0979-10-01294-2` / `url: https://doi.org/10.1090/S0273-0979-10-01294-2` (or https://arxiv.org/abs/0904
- **U45__audit-005** [major, conf 97, L1] `PhysProof/Physics/GUT/SymmetryBreaking.lean:108-117 (REFERENCES block)` · **confirmed** / novel / fix_ok  
  Both REFERENCES entries attribute 'Georgi & Glashow (1974)' -- the 1974 PRL that founded SU(5) -- to doi 10.22215/etd/2024-16314, which is a 2024 Carleton University MSc dissertati  
  ↳ evidence: crossref: GET https://api.crossref.org/works/10.22215/etd/2024-16314 -> type dissertation (Master of Science), title 'Analysis of the 2 Flavour SU(5) Georgi-Glashow Model', author Jonathan Ponnudurai,  
  ↳ fix: Replace both doi/url lines with 10.1103/PhysRevLett.32.438 (matching AnomalyCancellation.lean:134), split the second entry's 'Langacker §4.2' into its own record (Langack
- **U45__audit-008** [major, conf 98, L1] `PhysProof/Physics/GUT/SymmetryBreaking.lean:58-63 ('## Main definitions' in the module docstrin` · **confirmed** / novel / fix_ok  
  All three names the module docstring advertises as its main definitions do not exist -- not in this file and not anywhere in the repository: `GUTHiggsField`, `mexicanHatPotential`,  
  ↳ evidence: grep -rn --include='*.lean' 'GUTHiggsField|mexicanHatPotential|stabilizerIsStandardModel' PhysProof/ returns exactly three hits, all of them the docstring lines 60, 61, 63 of SymmetryBreaking.lean its  
  ↳ fix: Rewrite lines 60-63 to name the actual declarations: `ScalarField` / `adjointHiggsPotential` / `gutBreakingVEV` / `vevStabilizer` / `stabilizer_is_standard_model`. Then a
- **U45__audit-011** [major, conf 92, L3] `PhysProof/Physics/GUT/Spin10Model.lean:130-139 (axiom Spin10 + three instance axioms), :214 (in` · **confirmed** / novel / fix_needs_change  
  Nothing anywhere in the repo constrains the two Spin(10) 'embeddings' to be embeddings, or Spin10 to be Spin(10). `inclSU5_Spin10 : SU5 ->* Spin10` and `inclPS_Spin10 : PatiSalamGr  
  ↳ evidence: grep -rn --include='*.lean' 'inclSU5_Spin10|inclPS_Spin10' PhysProof/ returns only the two axiom declarations, the commutativity axiom/theorem, the two `#check`s, and four conjunct sites in Targets/Gr  
  ↳ fix: State what 'embedding' means: add `axiom inclSU5_Spin10_injective : Function.Injective inclSU5_Spin10` next to the map (and the PS analogue with its intended Z2 kernel, `  
  ↳ **verifier:** Two additions the fix needs. (1) PROTOCOLS.md:45-52 requires any new axiom to be registered in PhysProof/Axioms/MathLibDebt.lean with an in-house retirement plan naming a PhysProof file and rough LOC; the proposed `inclSU5_Spin10_injective` / `inclPS_Spin10_ke

### U46__audit — 26 findings (6 major, 15 minor, 5 enhancement)

- **U46__audit-001** [major, conf 95, L3] `PhysProof/Physics/QFT/Axioms/LCQFT.lean:311-333 (LocCovQFTTheory.einsteinCausality)` · **confirmed** / partially / fix_needs_change  
  The `einsteinCausality` field of `LocCovQFTTheory` is the syntactic tautology `push f₁ _a₁ = push f₁ _a₁` (closed by `rfl` for every functor), while the structure docstring (lines   
  ↳ evidence: grep -n 'push f₁ _a₁ = push f₁ _a₁' PhysProof/Physics/QFT/Axioms/LCQFT.lean → 327; grep -n 'cannot be satisfied by' → 315; grep -n 'nolint synTaut' → 348. Consequence: every `LocCovQFT` extends to a `  
  ↳ fix: Statement-strength-preserving options, both L3: (a) replace the rfl field by an opaque placeholder Prop `EinsteinCausalityP A f₁ f₂` with a named, debt-registered axiom e  
  ↳ **verifier:** Downgrade to minor. The only undisclosed defect is one docstring sentence: LCQFT.lean:313-315 asserts of BOTH fields that they 'cannot be satisfied by `True`', which is false of `einsteinCausality` (rfl inhabits it for every functor). L1 fix: amend that senten
- **U46__audit-009** [major, conf 95, L3] `PhysProof/Physics/QFT/Axioms/LCQFT.lean:304-308 IsCauchyMorphism, :343-346 LocCovQFTTheory.time` · **confirmed** / novel / fix_needs_change  
  Because `IsCauchyMorphism M N f` unfolds (under the four `.placeholder` axioms) to `(Set.range f.map).Nonempty`, the `timeSlice` field demands `Function.Surjective (push f)` for EV  
  ↳ evidence: Probe agents/U46/probe1.lean (run 2026-09-05 via lake env lean): `theorem probe_every_nonempty_region_surjects (A : LocCovQFTTheory) (O : Set MinkowskiSpace) (hO : O.Nonempty) : Function.Surjective (c  
  ↳ fix: L3 (statement change, strength-preserving): make the Cauchy predicate carry real content that is statable TODAY over the causal mixin — e.g. `IsCauchyMorphism M N f [Caus  
  ↳ **verifier:** Same finding, kernel-confirmed, with two corrections. (1) 'relative_cauchy_evolution_unconditional is a physically FALSE statement' overstates: the theorem is true (it is a projection of the timeSlice field); what is defective is that its hypothesis predicate 
- **U46__audit-010** [major, conf 95, L3] `PhysProof/Physics/QFT/Axioms/HaagKastler.lean:882-899 wightman_to_haagKastler_unconditional (an` · **confirmed** / already_handled / fix_needs_change  
  The 'UNCONDITIONAL Wightman-to-Haag-Kastler' capstone `∃ hk : HKTheory, ∀ Δ, qft.hasMassGap Δ → hk.hasMassGap Δ` is degenerately TRUE with no axioms: the constant net (algebra O :=  
  ↳ evidence: Probe agents/U46/probe2.lean (2026-09-05, lake env lean, exit clean): `noncomputable def trivialHK : HKTheory.{0,0}` typechecks with all fields (locality := mul_comm, vacuum_positive via Complex.normS  
  ↳ fix: L3 (statement strengthening, never weakening): restate the unconditional target so the net is BUILT FROM qft — e.g. `∃ hk : HKTheory, hk.net.globalAlgebra = (H →L[ℂ] H) ∧  
  ↳ **verifier:** Re-file as the s803 residue rather than as a new finding: the degeneracy is documented (META/citation-audit-verification-s803.md §Understatement 3, 2026-08-11) but nothing landed in source and no proposal tracks it. Prefer s803's named repair over the finding'
- **U46__audit-011** [major, conf 92, L3] `PhysProof/Physics/QFT/Axioms/HaagKastler.lean:882-899 wightman_to_haagKastler_unconditional; .s` · **confirmed** / novel / fix_ok  
  `.sorry-db` records `wightman_to_haagKastler_unconditional` as proof_kind=genuine (tags capstone, honest-unconditional) although its entire warrant is the two bespoke axioms `borch  
  ↳ evidence: python3 -c "import json;[print(r['name'],r['proof_kind'],r['tags']) for r in json.load(open('.sorry-db'))['sorrys'] if 'wightman_to_haagKastler_unconditional' in r['name']]" → genuine ['capstone','hon  
  ↳ fix: L3 (taxonomy): reclassify to axiom_discharged (transitively), matching the s797 CPT correction; run detect-conclusion-defeq-axiom.py mode obtain_rebuild_transitive on thi  
  ↳ **verifier:** Same finding, plus the mechanism: re-running detect-conclusion-defeq-axiom.py will NOT catch this. The detector needs a new pattern — a theorem whose entire body is an anonymous constructor of axiom applications — added to `analyze_theorem`, otherwise the recl
- **U46__audit-016** [major, conf 88, L3] `PhysProof/Physics/QFT/Axioms/OsterwalderSchrader.lean:660-672 OSTheory.hasMassGap, :690-699 has` · **partially** / partially / fix_needs_change  
  `OSTheory.hasMassGap Δ` is satisfiable ONLY by theories with `schwingerFn 2 ≡ 0`. Reason: `schwinger_linear` makes S₂ ℝ-linear on ALL functions and `hasMassGap` demands `∀ f, S₂ f   
  ↳ evidence: sed -n 620-700,845-905p PhysProof/Physics/QFT/Axioms/OsterwalderSchrader.lean; the four-hypothesis theorem at 884-903 is exactly the lemma the argument needs; consumers: grep -rln 'OSTheory.hasMassGap  
  ↳ fix: L3: (a) prove `OSTheory.hasMassGap_imp_schwinger_two_zero : os.hasMassGap Δ → ∀ f, os.schwingerFn 2 f = 0` in-house as the mechanical tripwire (the s788-790 lesson: corre  
  ↳ **verifier:** Keep the finding at major but restate the warrant. Established (kernel-checked): `OSTheory.hasMassGap` admits no theory whose representing kernel is nonzero a.e., hence no theory with a physical two-point function — which closes the question s803 left open ('w
- **U46__audit-018** [major, conf 95, L3] `PhysProof/Physics/QFT/Axioms/CPTTheorem.lean:781-785 wightman_forward_tube_analyticity_axiom (c` · **confirmed** / already_handled / fix_needs_change  
  Axiom A asserts `WightmanForwardTubeProperty qft`, a Prop that is kernel-provable for every qft (ζ₀ = (i,0,0,0), F ≡ 1 — the docstring itself names the witness). Since B and C are   
  ↳ evidence: Probe agents/U46/probe3.lean (2026-09-05): `probe_jost_trivial (qft) : JostPointReflectionProperty qft` — #print axioms → [propext, Classical.choice, Quot.sound]; `probe_cpt_from_D_alone` (the exact c  
  ↳ fix: L3: give `WightmanForwardTubeProperty` real content — require the extension to match `qft.smearedWightmanFunction` on real boundary points (e.g. `∀ x : Fin 4 → ℝ, F (fun   
  ↳ **verifier:** Re-file as the s803 residue. The one genuinely un-corrected surface is the module narrative at CPTTheorem.lean:451-452 — 'the combined theorem is genuine derivation work rather than a single-axiom dispatch' — which the s797 correction 1050 lines below retired 

### U47__audit — 19 findings (1 critical, 3 major, 12 minor, 3 enhancement)

- **U47__audit-001** [critical, conf 80, L3] `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean:847 schwingerDysonCondition; PhysProof/Physics` · **confirmed** / novel / fix_needs_change  
  The 'Schwinger-Dyson' conjunct of hasClassicalLimit demands W2(D f, g) = -i * integral f*g for the WIGHTMAN (non-time-ordered) two-point function <Omega, phi_i(Df) phi_i(g) Omega>.  
  ↳ evidence: Statement: WightmanAxioms.lean:875-889 (`@inner ℂ H _ qft.vacuum (qft.fieldMap i Df (qft.fieldMap i g vac) : H) = -Complex.I * ((∫ x, f x * g x : ℝ) : ℂ)`). Docstring line 810-812 cites 'D_x W_2(x,y)   
  ↳ fix: L3 statement change (do not weaken the Clay target, replace the false conjunct by a true one): (a) restate the quantum/classical tie honestly as the homogeneous smeared f  
  ↳ **verifier:** Keep severity critical, but split it into the two independent defects the evidence actually establishes, because the second is the cheaper and more certain one: (D1) the SD conjunct states the time-ordered/Feynman identity of the Wightman two-point function an
- **U47__audit-003** [major, conf 92, L3] `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean:651 WightmanTheory.fieldMap (docstring 640-650` · **confirmed** / novel / fix_needs_change  
  W4 (fields are operator-valued TEMPERED DISTRIBUTIONS) is not encoded: `fieldMap : FieldIndex → SchwartzSpace4 → (commonDomain →ₗ[ℂ] commonDomain)` is a bare function of the test f  
  ↳ evidence: `#print PhysProof.WightmanTheory` (probe1) lists 23 fields; the only ones mentioning fieldMap are fieldMap, covariance, locality — none is linear or continuous in the SchwartzSpace4 argument. grep 'fi  
  ↳ fix: L3: retype `fieldMap : FieldIndex → (SchwartzSpace4 →ₗ[ℝ] (commonDomain →ₗ[ℂ] commonDomain))` (or reuse OperatorValuedDistribution) and add a weak-continuity field `∀ α x  
  ↳ **verifier:** Confirmed; severity major is right. FIX needs change on both branches. (i) The retype branch is much larger than 'L3': `SchwartzSpace4 ->L[R] (commonDomain ->L[C] commonDomain)` changes the type of a field used by `covariance`, `locality`, `applyFieldOps`, `sm
- **U47__audit-008** [major, conf 85, L3] `PhysProof/Physics/QFT/Axioms/Reconstruction.lean:1845 os_reconstruction_with_mass_gap_and_nontr` · **confirmed** / partially / fix_needs_change  
  `OSTheory.hasMassGap` (neighbour OsterwalderSchrader.lean:660-668) demands a representing kernel K with `∀ x y, |K (combinePoints x y)| ≤ C * exp(-Δ*|x 0 - y 0|)` — a POINTWISE bou  
  ↳ evidence: OsterwalderSchrader.lean:660-668 (pointwise bound over all x y); OSforGFF peer library (scratchpad/agents/mathlib-lean/OSforGFF/OSforGFF/Legacy/Dim4Bessel.lean, BesselK1Analytics.lean) formalises the   
  ↳ fix: L3 statement change in the neighbour def (report also under unit 46 if OsterwalderSchrader.lean is theirs), with the axiom and the open sorry moving with it: state the Eu  
  ↳ **verifier:** Confirmed, severity major. Two corrections. (1) OVERCLAIM to trim: 'the only OS theories in the conclusion's range are S_2 = 0 ones' is right in PHYSICS but is not established in Lean -- `OSTheory` does not force K to be Euclidean-invariant as a kernel, so a f
- **U47__audit-011** [major, conf 90, L3] `PhysProof/Physics/QFT/Axioms/Reconstruction.lean:1433 OS_timeSemigroup_c0; PhysProof/Physics/QF` · **confirmed** / partially / fix_ok  
  `OS_timeSemigroup_c0 (_os : OSTheory)` is closed by the constant witness ℂ with the identity semigroup; `_os` is unused and the statement admits no failing input — the s888 definit  
  ↳ evidence: probe1: `#print axioms OS_timeSemigroup_c0` → [propext, Classical.choice, Quot.sound]; body lines 1454-1464 (`refine ⟨ℂ, ..., ContinuousLinearMap.id ℂ ℂ ...⟩`). .sorry-db dump: OS_timeSemigroup_c0 pro  
  ↳ fix: L3 taxonomy: add OS_timeSemigroup_c0 and OS_reconstruction_unconditional to `.inhabitation-only.json` (Bucket C) so they leave the headline count, and update the .sorry-d  
  ↳ **verifier:** Confirmed; the L3 registry addition is the right instrument and the right level (.inhabitation-only.json's authority line makes membership a taxonomy decision). Two additions. (1) The under-claim is as reportable as the over-claim: the DB description says OPEN

### U48__audit — 25 findings (1 critical, 7 major, 11 minor, 6 enhancement)

- **U48__audit-011** [critical, conf 99, L3] `PhysProof/Physics/QFT/Constructive/ThermodynamicLimit.lean:139-144 FiniteVolumeSchwingerFamily.` · **confirmed** / novel / fix_ok  
  `structure FiniteVolumeSchwingerFamily (d) where schwingerAtVolume : ℕ → (n : ℕ) → SchwingerFunction n; volume_pos : ∀ L, 0 < L` — the field `volume_pos` has type `∀ L : ℕ, 0 < L`,  
  ↳ evidence: Probe agents/U48/probe3b.lean typechecks: `theorem finiteVolumeSchwingerFamily_empty (d) : IsEmpty (FiniteVolumeSchwingerFamily d) := ⟨fun fam => absurd (fam.volume_pos 0) (lt_irrefl 0)⟩`; `#check @Fi  
  ↳ fix: L3 (structure field change; consumers only inside this module + Targets/ConstructiveProofChain.lean names the theorem as a string): delete `volume_pos` (the `0 < L` guard  
  ↳ **verifier:** Confirmed; critical severity is right. Three corrections/additions to the finding. (1) The proposal id is wrong: the s803 `hdec` collapse is filed as prop-2026-08-10-001 (OPEN, level 2, session 803, 'Restate the thermodynamic-limit decay hypothesis with a test
- **U48__audit-001** [major, conf 95, L3] `PhysProof/Physics/QFT/Constructive/ClusterExpansion.lean:407 cluster_expansion_exponentialDecay` · **confirmed** / novel / fix_ok  
  The conclusion `∃ C, 0 < C ∧ pressure model (X ∪ Y) ≤ C * exp(-m*d)` admits NO failing input: for any finite pressure P ≥ 0 and any real m, d, the witness C := P*exp(m*d) + 1 works  
  ↳ evidence: Statement at lines 407-416; docstring 'Scope of the current proof' admits `polymerDistance ≡ 1` but not that the existential is tautological. Check: `example (P m d : ℝ) (hP : 0 ≤ P) : ∃ C, 0 < C ∧ P   
  ↳ fix: L3: either (a) register in `.inhabitation-only.json` (s888 Bucket C class) so the headline count drops by one, or (b) restate with a C independent of X,Y: `∃ C, 0 < C ∧ ∀  
  ↳ **verifier:** Confirmed as written; severity major stands. Add to the fix: the registry entry must be filed under the existing authority (prop-2026-08-20-002 / prop-2026-08-26-001 D3), and the headline surfaces that would move by one are .proof-kind-summary.json, README/ROA
- **U48__audit-002** [major, conf 92, L1] `PhysProof/Physics/QFT/Constructive/ClusterExpansion.lean:135-155 NARRATIVE block` · **confirmed** / novel / fix_ok  
  The NARRATIVE block over-claims: 'weakCoupling_massGap proves that for sufficiently large coupling parameter beta (weak coupling), the lattice theory exhibits a positive mass gap D  
  ↳ evidence: grep -n 'kp_bound' ClusterExpansion.lean → only the field declaration (l.259) and the projection lemma `kp_implies_local_bound` (l.657). Proof of cluster_expansion_convergence (l.331-345) uses `kp.siz  
  ↳ fix: L1: rewrite the NARRATIVE paragraph to match the in-file 'What this theorem proves vs. claims' scope: pressure = ∑|z| by definition, the bound follows from a ≥ 0, Δ = β/2  
  ↳ **verifier:** Confirmed. One wording correction to the claim: 'kp_bound is used by NO theorem in the file' is false as written -- it IS consumed by `kp_implies_local_bound` (l.652-656); the accurate statement (and the one the finding's own evidence line makes) is that its o
- **U48__audit-004** [major, conf 96, L3] `PhysProof/Physics/QFT/Constructive/ContinuumLimit.lean:276-296 yang_mills_continuum_limit` · **confirmed** / novel / fix_ok  
  The 'Millennium Prize Problem' theorem's conclusion `∃ Δ', ContinuumMassGap Δ'` is equivalent (by the file's own `continuumMassGap_iff_pos`, l.397) to `∃ Δ', 0 < Δ'`, which is unco  
  ↳ evidence: continuumMassGap_iff_pos (l.397-402) proves ContinuumMassGap Δ ↔ 0 < Δ; the conclusion of yang_mills_continuum_limit is ∃ Δ', ContinuumMassGap Δ'. Probe: `example (G : Type) [Group G] [TopologicalSpac  
  ↳ fix: L3 (statement change, preserves strength): make the conclusion mention the hypothesised gap so the hypotheses become load-bearing, e.g. conclude `0 < Δ ∧ (∀ a, 0 < a → 0   
  ↳ **verifier:** Confirmed, and the claim can be sharpened: the defect is not only that the hypotheses are dispensable, it is that the conditional form is a strictly weaker statement than the unconditional theorem eleven lines below it, so 'the Millennium content is entirely i
- **U48__audit-006** [major, conf 95, L3] `PhysProof/Physics/QFT/Constructive/LatticeGaugeTheory.lean:229 LatticeSites, :241 LatticeLinkVa` · **confirmed** / partially / fix_ok  
  `LatticeSites d L : Type := Fin L → Fin d → ℤ` is documented as 'the finite hypercubic lattice Λ = {0,…,L−1}^d'. The type is L independent copies of ℤ^d (a function from Fin L to ℤ  
  ↳ evidence: sed -n 229,275p LatticeGaugeTheory.lean; grep -rn 'LatticeSites' PhysProof → only the definition. LatticeRectangle.lean:41-45 (relevance) and :60-64 describe the type as infinite. Consumers of the `Fi  
  ↳ fix: L3 (statement-level type change, consumers: SymmetryRecovery.lean, Targets/MassGapFromLattice.lean): retype sites as `Fin d → ZMod L` (= LatticeRectangle.Site, already pe  
  ↳ **verifier:** Confirmed; handled=partially. The INFINITENESS is already on record in-tree: LatticeRectangle.lean:14 ('LatticeGaugeTheory's own link type is Fin L -> Fin d -> Z -- an INFINITE type, as its docstring concedes') and l.30. Novel here are (a) that L means copy-co
- **U48__audit-012** [major, conf 95, L3] `PhysProof/Physics/QFT/Constructive/ThermodynamicLimit.lean:155-225 thermodynamic_limit_exists /` · **confirmed** / novel / fix_needs_change  
  The three headline theorems conclude `∃ os_inf : OSTheory, os_inf.hasMassGap Δ₀` from `huniform : ∀ L, 0 < L → ∃ os_L, os_L.hasMassGap Δ₀` by `exact huniform 1 one_pos` — the concl  
  ↳ evidence: sed -n 155,225p; .sorry-db entries 155/183/205/500 proof_kind genuine; baseline unused-hyp lines 687-691 flag hd, family, hΔ₀. Probe: `example : ∃ (m C : ℝ), 0 < m ∧ 0 < C := ⟨1, 1, one_pos, one_pos⟩`  
  ↳ fix: L3 for .sorry-db proof_kind: reclassify the trio + `thermodynamic_limit_full` as `specified`; L1: extend `detect-conditional-form.py` to flag bodies of the form `exact h   
  ↳ **verifier:** Confirmed on every fact, but the FIX has the wrong destination bucket and the wrong order. Given U48__audit-011 (the structure is uninhabited, proved in the kernel), these four are not merely `specified` -- they are VACUOUS, a strictly worse bucket, and reclas
- **U48__audit-014** [major, conf 97, L3] `PhysProof/Physics/QFT/Constructive/RenormalizationGroup.lean:229-296 asymptotic_freedom_SUN (an` · **confirmed** / novel / fix_ok  
  `asymptotic_freedom_SUN (N) (hN : 2 ≤ N) : ∃ rg : RGFlow, AsymptoticFreedom rg ∧ rg.betaFunction = fun g => -(betaCoefficient_SUN N) * g^3` is inhabitation-only: `RGFlow.betaFuncti  
  ↳ evidence: Probe agents/U48/probe2.lean: `example (N : ℕ) : ∃ (rg : RGFlow), AsymptoticFreedom rg ∧ rg.betaFunction = fun g => -(betaCoefficient_SUN N) * g ^ 3 := ⟨⟨fun a => a, fun _ h => h, _⟩, tendsto_nhdsWith  
  ↳ fix: L3 (statement strengthening): add to `RGFlow` a field `rg_equation : ∀ a, 0 < a → HasDerivAt (fun t => coupling (Real.exp t)) (betaFunction (coupling (Real.exp t))) (Real  
  ↳ **verifier:** Confirmed as written; severity major stands. Two practical notes for the fix. (1) Blast radius of the L3 RGFlow field addition is small and worth stating: `grep -rn RGFlow --include=*.lean PhysProof` returns only ContinuumLimit.lean (structure l.175, Asymptoti
- **U48__audit-015** [major, conf 92, L3] `PhysProof/Physics/QFT/Constructive/SymmetryRecovery.lean:279-285 WilsonActionClassicalLimitHold` · **confirmed** / partially / fix_needs_change  
  Three declared axioms of the form `opaque X : Prop` + `axiom X.placeholder : X`. An opaque Prop with no definition has NO mathematical content: the axiom asserts an unspecified pro  
  ↳ evidence: sed -n 279,285p; 307,314p; 532,538p SymmetryRecovery.lean; census carriers: each placeholder carried only by its own theorem; grep -n 'Holds.placeholder' PhysProof/Axioms/MathLibDebt.lean l.1192,1195,  
  ↳ fix: L3: replace each opaque Prop with a stated `def : Prop` and a `sorry` theorem, preserving intended strength: (1) `WilsonActionClassicalLimit : Prop := ∀ (smooth connectio  
  ↳ **verifier:** Confirmed on facts, but the framing over-claims and the fix over-reaches. handled=partially: the opaque-Prop shape is a deliberate, endorsed pattern (the docstrings say 'Upgraded (session 244) from True := by trivial to opaque', and the s240 pattern note is st

### U49__audit — 16 findings (4 major, 8 minor, 4 enhancement)

- **U49__audit-001** [major, conf 95, L3] `PhysProof/Physics/QFT/Constructive/WickRotation.lean:315 theorem schwinger_two_point_decay` · **confirmed** / partially / fix_ok  
  The conclusion `∃ C, 0 < C ∧ ∀ τ ≥ 1, ∃ S₂_value : ℝ, |S₂_value| ≤ C * exp(-Δ τ)` is inhabited by S₂_value := 0 for EVERY os and EVERY Δ; the mass-gap hypothesis `hgap` (and `hΔ`)   
  ↳ evidence: Probe /tmp/claude-1000/-home-mischa-projects-PhysProof/acb3d66c-5778-40c3-8a24-b89d8a33e7d2/scratchpad/agents/U49/probe1.lean: `theorem probe_schwinger_conclusion_vacuous (os : OSTheory) (Δ : ℝ) : ∃ C  
  ↳ fix: L3 statement change preserving intent: tie the value to the theory's own kernel. E.g. `theorem schwinger_two_point_decay (os : OSTheory) (Δ : ℝ) (hgap : os.hasMassGap Δ)   
  ↳ **verifier:** Severity major stands. Two corrections. (1) Cite the prior report: META/audit-2026-08-06-agent-summaries.md:777 already named this; the finding is a re-report of an unremediated known defect, not a first discovery. (2) That prior report points at `schwingerTwo
- **U49__audit-002** [major, conf 90, L3] `PhysProof/Physics/QFT/Constructive/WickRotation.lean:269 wick_rotation_wightman_to_schwinger; :` · **confirmed** / partially / fix_ok  
  .sorry-db records both theorems as status=done, proof_kind=genuine, yet both carry `sorryAx` in their kernel closure (via Reconstruction.lean's honest sorry `Wightman_massGap_impli  
  ↳ evidence: Probe #print axioms: 'PhysProof.wick_rotation_wightman_to_schwinger' depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]; 'PhysProof.massGap_equivalence' depends on axioms: [propext, s  
  ↳ fix: L3 taxonomy: reclassify massGap_equivalence as proof_kind=specified (conditional-form) and mark both as transitively-sorry'd (the honest-count framework has no 'sorry-in-  
  ↳ **verifier:** Correct the claim "the machine record does not [say so]" -- .genuine-closure-report.json DOES record both, by name, in bucket "sorry", and has since s849; the gap is that .sorry-db and the headline genuine count are not joined to it. Restate the finding as: th
- **U49__audit-006** [major, conf 88, L3] `PhysProof/Physics/QFT/Constructive/WickRotation.lean:214 opaque WickTwoPointCompatible; :225 ax` · **partially** / partially / fix_needs_change  
  `WickTwoPointCompatible` is an opaque Prop with zero defining content, `WickTwoPointCompatible.placeholder` is an axiom inhabiting it for EVERY (wightman, os) pair, and the sole fi  
  ↳ evidence: Probe1: `example (w : WightmanTheory FieldIndex H) (os : OSTheory) : WickRotation w os := {}` compiles (default field = the axiom). Census carriers['PhysProof.WickTwoPointCompatible.placeholder'] = [i  
  ↳ fix: L3: replace the opaque Prop with a real two-point identification now expressible in-tree, e.g. `def WickTwoPointCompatible (qft) (os) : Prop := ∃ K, (∀ f, os.schwingerFn   
  ↳ **verifier:** Keep severity major on the mechanism, drop the PROTOCOLS/MathLibDebt half entirely (refuted: frontierResearchItems, not mathlibDebtItems, and that list's documented criterion requires no file/LOC plan). Minimal repair, L2/L3: DELETE the field's default value a
- **U49__audit-014** [major, conf 82, L3] `PhysProof/Physics/QFT/Constructive/TransferMatrix.lean:748 theorem transferMatrix_positive_unco` · **confirmed** / already_handled / fix_ok  
  Tagged `capstone`, `honest-unconditional`, proof_kind=genuine in .sorry-db, yet its entire nontrivial content (`d ≥ 2 ∧ L ≥ 1`) is `exact transferMatrix_spectral_square_root_exists  
  ↳ evidence: Probe #print axioms: 'transferMatrix_positive_unconditional' depends on [propext, Classical.choice, Quot.sound, Constructive.transferMatrix_spectral_square_root_exists]. Census: impure with that axiom  
  ↳ fix: L3 taxonomy: classify as axiom-discharged (or introduce a 'axiom-carrying capstone' sub-bucket), since a by_cases wrapper around an axiom whose conclusion is the goal is   
  ↳ **verifier:** Re-file as a comment on prop-2026-08-08-001 (open since s798), not as a new L3 proposal -- and note that the proposal has now been pending ~105 sessions, which is itself the reportable fact. Correct one framing: the finding says 'the classification rests on th

### U50__audit — 16 findings (1 critical, 4 major, 7 minor, 4 enhancement)

- **U50__audit-007** [critical, conf 90, L3] `PhysProof/Physics/QFT/FreeField/ScalarField.lean:898-906 (`private axiom freeScalarField_fieldM` · **confirmed** / already_handled / fix_needs_change  
  The axiom asserts `segalFieldFn m hm f` is ADDITIVE on ALL of `ScalarFockSpace m hm` (commonDomain := ⊤), for EVERY test function f. It is FALSE, by the same mechanism the file's s  
  ↳ evidence: Census carriers of `_private…freeScalarField_fieldMap_map_add_axiom` (9): PhysProof.freeScalarField, freeScalarField_isWightman, freeScalarField_massGap, freeScalarField_twoPoint, free_scalar_has_mass  
  ↳ fix: L3 (statement change to a public structure value + axiom set). Honest repair, mirroring s651's `ccr` fix: (1) define `finiteParticleSubmodule h : Submodule ℂ (BoseFockSpa  
  ↳ **verifier:** `private axiom freeScalarField_fieldMap_map_add_axiom` (ScalarField.lean:898-906), consumed as the `map_add'` field of `freeScalarField.fieldMap` (1032), asserts additivity of `segalFieldFn` on ALL of ScalarFockSpace (commonDomain = top) and is FALSE. Kernel-c
- **U50__audit-001** [major, conf 97, L1] `PhysProof/Physics/QFT/FreeField/FockSpace.lean:2340-2356 (`FermionNParticleSpace` docstring, li` · **confirmed** / novel / fix_ok  
  The docstring of `FermionNParticleSpace` asserts the four analytic instances derive 'No sorrys, no axioms', but the census shows `FermionNParticleSpace`, `.instUniformSpace`, `.ins  
  ↳ evidence: `.axiom-closure-census.json` impure entries: PhysProof.FermionNParticleSpace, PhysProof.FermionNParticleSpace.instCompleteSpace/.instInnerProductSpace/.instNormedAddCommGroup/.instUniformSpace each li  
  ↳ fix: Docstring only (L1): replace 'No sorrys, no axioms.' at line 2352 with 'No sorrys; the transitive closure carries the four private `fermionDualMapExt*` axioms through `fe  
  ↳ **verifier:** FockSpace.lean:2352 'No sorrys, no axioms.' in the FermionNParticleSpace docstring is false: the decl and all four instances carry the private axioms fermionDualMapExt{,_add,_smul,_iotaMulti} in their transitive closure (verified by #print axioms). The identic
- **U50__audit-002** [major, conf 90, L1] `PhysProof/Physics/QFT/FreeField/FockSpace.lean:784-788 (`private axiom bosonGramPerm_cons_lapla` · **confirmed** / partially / fix_needs_change  
  The permanent Laplace-expansion axiom is TRUE and retirable in roughly 40-80 LOC with material already in the pinned Mathlib: `Equiv.Perm.decomposeFin : Perm (Fin n.succ) ≃ Fin n.s  
  ↳ evidence: grep: `.lake/packages/mathlib/Mathlib/LinearAlgebra/Matrix/Permanent.lean:32:def permanent`; `Mathlib/LinearAlgebra/Matrix/Determinant/Basic.lean:760 det_succ_row_zero` (proof via `det_succ_column_zer  
  ↳ fix: L1 (private lemma replacing a private axiom, statement unchanged): prove `bosonGramPerm h (Fin.cons f g) k = ∑ j, ⟪f, k j⟫ * bosonGramPerm h g (fun i => k (j.succAbove i)  
  ↳ **verifier:** `private axiom bosonGramPerm_cons_laplace` (FockSpace.lean:784-788) is TRUE and provable pure-kernel in ~45 LOC -- verified by an independent probe that proves the axiom's exact statement shape over an arbitrary InnerProductSpace C h with closure [propext, Cla
- **U50__audit-003** [major, conf 92, L2] `PhysProof/Physics/QFT/FreeField/FockSpace.lean:1734-1754 (`private axiom fermionDualMapExt`, `_` · **confirmed** / novel / fix_ok  
  The four-axiom family is retirable WITHOUT any semilinear exterior-power universal property and without the 700-LOC 'alternation on PiTensorProduct' plan in MathLibDebt.lean (~line  
  ↳ evidence: Probe /tmp/claude-1000/-home-mischa-projects-PhysProof/acb3d66c-5778-40c3-8a24-b89d8a33e7d2/scratchpad/agents/U50/probe_fermion_trick.lean (127 lines, imports only Mathlib) compiles with `lake env lea  
  ↳ fix: L2 (multi-declaration refactor inside one file, statements of public theorems unchanged): (1) add `fermionConjGramLin`, `fermionGramAlternatingConj : h [⋀^Fin n]→ₗ[ℂ] (⋀[  
  ↳ **verifier:** The four private axioms fermionDualMapExt{,_iotaMulti,_add,_smul} (FockSpace.lean:1734-1754), which sit in the closure of 84 declarations (the entire FermiFockSpace half), are AVOIDABLE -- verified by an independently re-run probe that compiles pure-kernel. Pu
- **U50__audit-008** [major, conf 95, L3] `PhysProof/Physics/QFT/FreeField/ScalarField.lean:1217-1249 (`theorem freeScalarField_massGap`),` · **confirmed** / partially / fix_needs_change  
  `freeScalarField_massGap` takes as hypotheses `h_vanish_below_gap` and `h_nonzero_above_gap`, which after `unfold WightmanTheory.hasMassGap HasMassGapB BorelPVM.HasGap` are EXACTLY  
  ↳ evidence: ScalarField.lean 1225-1227: `unfold WightmanTheory.hasMassGap HasMassGapB BorelPVM.HasGap; exact ⟨hm, h_vanish_below_gap, h_nonzero_above_gap⟩`. `.sorry-db`: {name: 'theorem freeScalarField_massGap',   
  ↳ fix: L3 (taxonomy/count + new statement): (1) reclassify `freeScalarField_massGap` as `specified` in `.sorry-db` / the classifier (headline done count unchanged, honest-proved  
  ↳ **verifier:** `freeScalarField_massGap` (ScalarField.lean:1217-1227) is conditional-form -- it takes the second and third conjuncts of its conclusion as hypotheses and returns `<hm, h_vanish_below_gap, h_nonzero_above_gap>` after three unfolds -- yet .sorry-db counts it sta

### U51__audit — 30 findings (11 major, 17 minor, 2 enhancement)

- **U51__audit-001** [major, conf 93, L3] `PhysProof/Physics/Quantum/SchrodingerEquation.lean:449 hydrogen_hamiltonian_selfadjoint_uncondi` · **confirmed** / partially / fix_ok  
  The `_unconditional` companion is classified `genuine` in .sorry-db (tags ['honest-unconditional']) but is inhabitation-only: its conclusion `∃ H_hilb _ _ _ (T : UnboundedOperator   
  ↳ evidence: Probe /tmp/claude-1000/-home-mischa-projects-PhysProof/acb3d66c-5778-40c3-8a24-b89d8a33e7d2/scratchpad/agents/U51/p1.lean compiles clean: `zeroOp : UnboundedOperator ℂ := {domain := ⊤, domain_dense :=  
  ↳ fix: Add an entry to .inhabitation-only.json for `hydrogen_hamiltonian_selfadjoint_unconditional` with reason quoting its own docstring (this is exactly the Bucket-C shape alr  
  ↳ **verifier:** Same defect and location; severity major stands. Corrections: (i) prior art - META/honest-count-triage-2026-06-12.md (s649) + prop-2026-06-12-001 (status 'expired' = rejected) already identified this declaration; the finding must cite them. (ii) The registry-e
- **U51__audit-002** [major, conf 97, L1] `PhysProof/Physics/Quantum/SchrodingerEquation.lean:47-49 and :137-141 (module header '## Sorry ` · **confirmed** / novel / fix_ok  
  Two module-level narrations state that this file still carries sorrys. It carries none. The header says 'Remaining proofs (`born_rule_preserved`, `hydrogen_hamiltonian_selfadjoint`  
  ↳ evidence: `grep -n sorry PhysProof/Physics/Quantum/SchrodingerEquation.lean` returns only prose/guard lines (48,49,139,385,460,462-470) — no `sorry` term. .sorry-db lists born_rule_preserved status=done proof_k  
  ↳ fix: Rewrite the '## Sorry status' section to: zero sorrys; `hydrogen_hamiltonian_selfadjoint` is CONDITIONAL-FORM (Kato–Rellich output taken as hypothesis) and `born_rule_pre  
  ↳ **verifier:** Unchanged; line refs tightened: the '## Sorry status' heading is at :46 (body :48-49), the NARRATIVE clause at :138-141. Worth adding to the same edit: the header also asserts `stationary_states_orthogonal` is 'fully proven' - true (:272), but that declaration
- **U51__audit-003** [major, conf 88, L3] `PhysProof/Physics/Quantum/SchrodingerEquation.lean:333 born_rule_preserved` · **confirmed** / partially / fix_ok  
  `born_rule_preserved` is conditional-form in substance and is classified `genuine`. Its hypothesis `hDerivZero : ∀ t, HasDerivAt (fun s => ∫ x, ‖ψ s x‖^2) 0 t` IS the physical cont  
  ↳ evidence: Proof body :350-360 uses only `hDerivZero`, `hDiff`, `hnorm`; `_hschrod` is underscore-bound and never referenced. `hDiff` is derivable: `fun t => (hDerivZero t).differentiableAt`. Baseline detector o  
  ↳ fix: Add `born_rule_preserved_unconditional (m hm V ψ) (hschrod : schrodingerWavefunction m hm V ψ) (regularity...) : ∀ t, ∫ x, ‖ψ t x‖^2 = ∫ x, ‖ψ 0 x‖^2` with a `sorry` body  
  ↳ **verifier:** Same defect, confirmed with a stronger reproducer than the finder's: the conclusion implies hDerivZero, so the pair is EQUIVALENT, not merely 'the hypothesis carries the physics'. Additions to the fix: (i) also add the in-source disclosure phrase 'conditional 
- **U51__audit-006** [major, conf 97, L1] `PhysProof/Physics/Quantum/HilbertSpaceQM.lean:730, :800, :822, :842, :886 (per-declaration docs` · **confirmed** / novel / fix_ok  
  Five per-declaration docstrings still narrate the Mandelstam-Tamm geodesic/cos² step as unfinished future work, while the SAME FILE proves it 400 lines later (s700). :730 'arccos|A  
  ↳ evidence: `grep -n 'forthcoming|still to come|future session|multi-session' HilbertSpaceQM.lean` -> lines 730, 800, 822, 842, 886. The referenced results exist in-file: `arccos_survivalProbability_le` :1224, `s  
  ↳ fix: Rewrite the five docstring clauses to point forward to the landed results by name (e.g. :730 -> 'the geodesic step arccos√P(t) ≤ ΔE·t is `arccos_survivalProbability_le` b  
  ↳ **verifier:** Unchanged.
- **U51__audit-007** [major, conf 96, L1] `PhysProof/Physics/Quantum/HilbertSpaceQM.lean:44-49 ('## Sorry status') and :122 (NARRATIVE)` · **confirmed** / novel / fix_ok  
  The module header and NARRATIVE describe a file that is roughly 700 lines out of date and mis-describe the degenerate `ehrenfest`. (a) '## Sorry status' lists exactly five theorems  
  ↳ evidence: `grep -c assert_no_sorry HilbertSpaceQM.lean` = 33 lines (32 guarded theorems + the header comment). Section :474-482 reads 'The `ehrenfest` lemma above is, by construction, degenerate: its hypothesis  
  ↳ fix: Regenerate '## Sorry status' from the guard block (32 guarded theorems, zero sorrys, zero local axioms), add `survivalAmplitude`/`survivalProbability`/`identityObservable  
  ↳ **verifier:** Unchanged; heading is at :46 rather than :44-49, and the guard count is 32 (grep -c = 33 counts the NARRATIVE mention).
- **U51__audit-014** [major, conf 95, L1] `PhysProof/Physics/Quantum/BellTheorem.lean:131 LocalHiddenVariableModel (consumers at :244 chsh` · **confirmed** / partially / fix_ok  
  `LocalHiddenVariableModel` has NO term-level producer anywhere in the repository — every one of its ~18 occurrences is a `∀ (model : …)` or `¬ ∃ (model : …)` binder. This is exactl  
  ↳ evidence: `grep -rn LocalHiddenVariableModel PhysProof/` -> 18 hits across BellTheorem.lean, Validation/ParticlePhysics/BellTest.lean, CHSHLoopholeFreeTest.lean, Foundations/QuantumDarwinism/NonlocalRealism.lea  
  ↳ fix: Land the probe's `detLHV` (about 20 LOC) in BellTheorem.lean as the named LHV witness, mirroring `identityObservable`, plus `chsh_inequality_sharp : ∃ model : LocalHidden  
  ↳ **verifier:** Same defect, same fix, severity major stands - but the finding must engage the prior disposition. Add: JOURNAL/session-845.md:239 and session-846.md:82 classified this structure as 'unwitnessed by design / vacuous-by-refutation'; that classification rests on a
- **U51__audit-019** [major, conf 92, L1] `PhysProof/Physics/Quantum/CloningOptimality.lean:90-106 ('## Honest scope — what is NOT proved ` · **partially** / novel / fix_needs_change  
  The module prices the cloning-optimality build on a reason that is false: 'PhysProof does not yet carry the CPTP/Choi-matrix formalism to state it at that witness level', and names  
  ↳ evidence: Probe /tmp/claude-1000/-home-mischa-projects-PhysProof/acb3d66c-5778-40c3-8a24-b89d8a33e7d2/scratchpad/agents/U51/p6.lean imports `PhysProof.Physics.Quantum.CloningOptimality` AND `QuantumInfo.Finite.  
  ↳ fix: Rewrite the 'Honest scope' paragraph to name the real remaining obligations rather than a nonexistent missing formalism: (i) express the Bužek-Hillery cloner as a `CPTPMa  
  ↳ **verifier:** Narrow the location to CloningOptimality.lean:75-91 ('## Honest scope - what is NOT proved here'), the single sentence 'PhysProof does not yet carry the CPTP/Choi-matrix formalism to state it at that witness level' plus the '~2-4 sessions estimated' costing, a
- **U51__audit-020** [major, conf 94, L1] `PhysProof/Physics/Quantum/BekensteinBound.lean:306 landauerBekensteinConsistent` · **confirmed** / novel / fix_ok  
  The module's whole stated purpose — the two-sided It-from-Bit constraint `n·T·ln2 ≤ E ∧ n ≤ 2πRE` — is a `def : Prop` with ZERO proved instances and zero consumers anywhere in the   
  ↳ evidence: `grep -rn 'landauerBekensteinConsistent' PhysProof/` returns only BekensteinBound.lean:306 (the definition) and its own docstrings — no consumer, no instance. Probe /tmp/claude-1000/-home-mischa-proje  
  ↳ fix: Land the probe's theorem in BekensteinBound.lean, next to `landauer_bekenstein_dual`, with the geometric reading in its docstring (`hRT` says the region is large enough t  
  ↳ **verifier:** Same finding and fix, with two corrections from the reproduction: (i) drop the `hn : 0 < n` binder - the theorem holds for every n, including 0, which makes it strictly stronger than the finder's statement; (ii) `landauerBound` lives in Targets/DigitalPhysicsB
- **U51__audit-021** [major, conf 90, L3] `PhysProof/Physics/Quantum/JacobsonDerivation.lean:732-733 VerlindeEntropicGravityHolds / .place` · **partially** / already_handled / fix_needs_change  
  The unit's only axiom is a bare-Prop placeholder with no retirement plan naming an in-house file or LOC, in violation of PROTOCOLS.md's rule that 'the plan must name a PhysProof fi  
  ↳ evidence: Probe /tmp/claude-1000/-home-mischa-projects-PhysProof/acb3d66c-5778-40c3-8a24-b89d8a33e7d2/scratchpad/agents/U51/p8.lean: `'PhysProof.Jacobson.verlinde_entropic_gravity' depends on axioms: [PhysProof  
  ↳ fix: Do NOT close the axiom. Give it a real statement and a real plan: (a) replace the `opaque Prop` with a spelled-out proposition in the JacobsonData idiom — an entropic-for  
  ↳ **verifier:** Downgrade to minor and restate as: the JacobsonDerivation Verlinde axiom is a Tier-4 frontier stub whose opacity means it can never be refuted and has no discharge target as a statement - a real property of the whole ~61-member frontierResearchItems class, dis
- **U51__audit-026** [major, conf 93, L3] `PhysProof/Physics/Quantum/HarmonicOscillator.lean:44 ('Main definitions') and :339-341 (hermite` · **confirmed** / novel / fix_ok  
  Two unproved mathematical claims are stated as if established. (a) 'hermiteFunction : the energy eigenstates phi_n forming an ONB of L^2(R)' — an orthonormal BASIS claim, i.e. COMP  
  ↳ evidence: `grep -n 'orthonormal|complete|total|HilbertBasis|OrthonormalBasis' HarmonicOscillator.lean` finds only `hermiteFunction_orthonormal` and `hermiteFunction_zero_normalized`. `grep -n 'Polynomial.hermit  
  ↳ fix: (1) Downgrade the 'Main definitions' line to what is proved: 'the orthonormal family φ_n (completeness/ONB not yet proved)'. (2) State the closed-form equivalence as a re  
  ↳ **verifier:** Unchanged; the 'Main definitions' line is :41 (finder said :44) and the hermiteFunction docstring :334-345. One addition: the bridge in fix item (2) must cross the physicists'/probabilists' convention gap explicitly - Mathlib's `Polynomial.hermite` is the PROB
- **U51__audit-030** [major, conf 86, L2] `PhysProof/Physics/Quantum/BellTheorem.lean:314 quantumCorrelation_singlet (consumed by :325 qua` · **confirmed** / partially / fix_ok  
  The QUANTUM side of the project's Bell anchor is a stipulated formula, not quantum mechanics. `noncomputable def quantumCorrelation_singlet (theta_a theta_b : ℝ) : ℝ := -(cos (thet  
  ↳ evidence: BellTheorem.lean:314-315 is the whole definition; :325-346 `quantum_violates_chsh` unfolds it and finishes with `cos_neg, cos_pi_sub, cos_pi_div_four` + `linarith` — no Hilbert-space object appears in  
  ↳ fix: THE single most valuable theorem this unit can support in ~one session — derive the correlation instead of stipulating it:

  theorem singlet_correlation_eq (θa θb : ℝ) :  
  ↳ **verifier:** Same defect and fix, with two corrections. (i) Acknowledge the existing partial closure: BellTest.lean:505-521 discloses the stipulation and singlet_correlation_matches_derived (:557) ties the theta = 0 point to MerminGHZ.ZZ_mulVec_singlet; the honest claim is

### U52__audit — 53 findings (15 major, 31 minor, 7 enhancement)

- **U52__audit-001** [major, conf 95, L1] `PhysProof/Targets/ConstructiveProofChain.lean:340 (step 4 keyResult) and :352 (step 5 keyResult` · **confirmed** / novel / fix_ok  
  Two of the ten ledger steps name keyResult declarations that do not exist anywhere in the library: step 4 `asymptotic_freedom` (real declaration is `asymptotic_freedom_SUN`, Renorm  
  ↳ evidence: grep -rnE '^(noncomputable )?(theorem|def|lemma) +(\S+\.)?(asymptotic_freedom|continuum_mass_gap)\b' PhysProof --include='*.lean' -> no hits; grep 'asymptotic_freedom_SUN' RenormalizationGroup.lean:22  
  ↳ fix: (a) Fix the two keyResult strings to real declaration names (`asymptotic_freedom_SUN`; `yang_mills_continuum_limit` or `ContinuumMassGap`). (b) Make the lint fail CLOSED   
  ↳ **verifier:** Accurate as written except for one detail: the claim says 'ten ledger steps' -- the ledger actually carries 14 ProofStep entries (10 pipeline + 4 auxiliary), so the ratio is 2 of 14, not 2 of 10. Severity 'major' is defensible on the fail-open-instrument groun
- **U52__audit-006** [major, conf 97, L1] `PhysProof/Targets/DigitalPhysicsBootstrap.lean:415-417 (kernel_simulable_by_bf docstring), :744` · **confirmed** / novel / fix_ok  
  The file narrates, in three places, that `kernel_simulable_by_bf` closes by 'two native_decide closures' and that the live trace of `universe_is_typechecker` 'ALSO contains Lean.of  
  ↳ evidence: Probe `lake env lean` on a file importing the module: `'PhysProof.universe_is_typechecker' depends on axioms: [propext, Classical.choice, Quot.sound]`; `'PhysProof.kernel_simulable_by_bf' depends on a  
  ↳ fix: Rewrite the three passages to record the current pure trace (dating the change); ADD `assert_pure_kernel universe_is_typechecker`, `assert_pure_kernel kernel_simulable_by  
  ↳ **verifier:** Confirmed, and the under-claim is worth more than 'major': this is a headline It-from-Bit result narrated as compiler-trusted when it is pure kernel, and the `#print axioms universe_is_typechecker` on the line immediately below the comment has been printing th
- **U52__audit-007** [major, conf 92, L1] `PhysProof/Targets/DigitalPhysicsBootstrap.lean:499-514 (landauer_bridge), :109-111, :523-527, :` · **confirmed** / partially / fix_ok  
  `landauer_bridge` is presented (header 'Mathematical Content 2', Part IV 'Claims 1 and 2 ... are now PROVED as theorems: ... landauer_bridge proves claim 2 [every computation is ph  
  ↳ evidence: DigitalPhysicsBootstrap.lean:511-514: `theorem landauer_bridge ... : 0 < landauerBound computation.steps T hT := landauerBound_pos ...`; :461 'The `sorry` is physical'; :523-527 'both are now PROVED a  
  ↳ fix: Docstring-level (L1): state that `landauer_bridge` is the positivity normalization of the Landauer cost and that the empirical bridge 'computation is physical' is NOT pro  
  ↳ **verifier:** Confirmed, with one mitigation the finding omits: the NOTE at :529-532 already discloses that the retired axiom `computation_is_physical` axiomatized exactly `0 < landauerBound n T hT`, i.e. the prose 'claim 2 is now proved' is honest about the AXIOM it replac
- **U52__audit-008** [major, conf 90, L3] `PhysProof/Targets/DigitalPhysicsBootstrap.lean:1000-1033 (verified_digital_physics_bootstrap); ` · **confirmed** / already_handled / fix_needs_change  
  `verified_digital_physics_bootstrap` concludes (A ∧ B) where B is the hypothesis `h_itfrombit` verbatim and A (`∃ detector encoding bfFuel output, bfRunOnInput ... = some output`)   
  ↳ evidence: Probe: `example : ∃ (detector : List BFInstruction) (encoding : List UInt8) (bfFuel : Nat) (output : List UInt8), bfRunOnInput detector encoding bfFuel = some output := ⟨[], [], 0, [], by decide⟩` ela  
  ↳ fix: (1) Add `verified_digital_physics_bootstrap_unconditional` with the honest statement the docstring names — detector output tied to `Metatheory.typeCheck env decl fuel = .  
  ↳ **verifier:** Reframe as a TRACKING gap, not a newly-discovered conditional-form defect -- the mathematics was disclosed in-file on 2026-08-06 and the finding should cite that note rather than present the analysis as new. Fix item (1) (an honest `_unconditional` companion w
- **U52__audit-015** [major, conf 90, L3] `PhysProof/Targets/GrandUnification.lean:352, :560, :626, :804 (conjunct 'Anomaly cancellation' ` · **confirmed** / partially / fix_ok  
  Several capstone conjuncts carry no kernel content beyond numeral arithmetic. (a) `anomaly_antifundamental.value + (anomaly_antisymmetric 5).value = 0` unfolds to `(-1 : ℤ) + (5 -   
  ↳ evidence: AnomalyCancellation.lean:188 `def anomaly_antifundamental : AnomalyCoefficient := ⟨-1⟩`, :195 `def anomaly_antisymmetric (N : ℕ) : AnomalyCoefficient := ⟨(N : ℤ) - 4⟩`, :237-239 `theorem anomaly_cance  
  ↳ fix: Apply the s647 treatment symmetrically: either (i) replace the SU(5) anomaly conjunct by an opaque `SU5AnomalyFreeHolds` carried by a named build-queue axiom with the in-  
  ↳ **verifier:** Confirmed, with a mitigation the finding omits and one gloss that is worse than reported. Mitigation: `anomaly_cancels_su5`'s OWN docstring (AnomalyCancellation.lean:229-234) already discloses the shape -- 'The group theory that makes those the right coefficie
- **U52__audit-022** [major, conf 93, L3] `PhysProof/Targets/HolographicEntropy.lean:312-319, :344-348, :369-373, :395-398 (the four *_unc` · **confirmed** / already_handled / fix_needs_change  
  All four `_unconditional` companions are self-flagged '⚠ VACUITY (flagged s579)' in their own docstrings — `bousso_..._unconditional` is `S = A/(4G) → S ≤ A/(4G)` (le_refl), the ot  
  ↳ evidence: .sorry-db: 'HolographicEntropy.lean 312 bousso_covariant_entropy_bound_unconditional done genuine [honest-unconditional]' (and 344/369/395 likewise); python3 check of .inhabitation-only.json entries -  
  ↳ fix: Register the four in `.inhabitation-only.json` (Bucket C) so they leave the headline count (L3 public count), and re-open the expired proposal with concrete restatements:  
  ↳ **verifier:** Confirmed but not novel -- present it as 'the expired proposals lapsed and the s888 bucket landed without them', citing prop-2026-05-31-001 / prop-2026-06-12-001 and META/mode-b-triage-s858.md, rather than as a new discovery. Two fix corrections. (1) The bucke
- **U52__audit-030** [major, conf 95, L3] `PhysProof/Targets/MassGapFromLattice.lean:1351-1369 (lattice_massGap_uniform)` · **confirmed** / novel / fix_ok  
  `lattice_massGap_uniform` — documented as 'the KEY UNSOLVED PART of the mass gap problem' — takes `(Δ₀) (hΔ₀ : 0 < Δ₀) (hbound : ∀ a > 0, latticeMassGap … a … ≥ Δ₀)` and concludes   
  ↳ evidence: MassGapFromLattice.lean:1363-1369 (quoted); .sorry-db 'MassGapFromLattice.lean 1351 theorem lattice_massGap_uniform done genuine []'; grep -n lattice_massGap_uniform mechanical-baseline.txt -> none; g  
  ↳ fix: (1) Reclassify as `specified` (L3 public count). (2) Add `theorem lattice_massGap_uniform_unconditional … : ∃ Δ₀ > 0, ∀ a > 0, latticeMassGap … ≥ Δ₀ := by sorry` tagged h  
  ↳ **verifier:** Confirmed; this is the strongest finding in the unit and I would raise it above 'major' -- it is a Clay-road theorem whose honest bucket is `specified` counted as `genuine`, with no `_unconditional` companion, in direct violation of the PROTOCOLS.md policy 'Ev
- **U52__audit-031** [major, conf 95, L2] `PhysProof/Targets/MassGapFromLattice.lean:787-798 (operatorLogTransferMatrix := fun _ => 0), :8` · **confirmed** / novel / fix_ok  
  `operatorLogTransferMatrix` is the constant zero map (`fun _ => 0`) and `latticeHamiltonian` is therefore identically zero, while its docstring says 'The lattice Hamiltonian H = -(  
  ↳ evidence: MassGapFromLattice.lean:792 `fun _ => 0`; :828 `-(1/(_a:ℂ)) • operatorLogTransferMatrix … ψ`; .sorry-db 'MassGapFromLattice.lean 787 def operatorLogTransferMatrix done genuine', '820 def latticeHamilt  
  ↳ fix: Short term (L1): add the stub disclosure to `latticeHamiltonian`'s docstring and reclassify both records (proof_kind `vacuous`/stub, not genuine). Medium term (L2, ~150 L  
  ↳ **verifier:** Confirmed. The most important half is the L1 one: `latticeHamiltonian`'s docstring makes four spectral claims about an object that is identically zero, and the disclosure sits in a comment inside a DIFFERENT declaration. Do that first. Two adjustments to the r
- **U52__audit-036** [major, conf 95, L3] `PhysProof/Targets/MassGapFromOS.lean:665-684 (ym_wightman_from_os), :551-573 (os_reconstruction` · **confirmed** / novel / fix_ok  
  The file's self-declared **Main theorem** `ym_wightman_from_os` is conditional-form and recorded as `genuine` in .sorry-db. It takes `(qft : WightmanTheory (yangMillsFieldContent G  
  ↳ evidence: sed -n 665,684p PhysProof/Targets/MassGapFromOS.lean; .sorry-db record: `MassGapFromOS.lean 668 theorem ym_wightman_from_os done genuine []` vs `559 os_reconstruction_with_mass_gap done specified`; me  
  ↳ fix: (a) Reclassify `ym_wightman_from_os` as `specified`/conditional-form in .sorry-db (L3 taxonomy). (b) Extend `detect-conditional-form.py` to follow single-`exact` delegati  
  ↳ **verifier:** Confirmed; all five fix items are correct and correctly scoped. Sharpen one thing and add one. Sharpen: item (b)'s 'transitive closure of the specified bucket' is the right idea but note the delegate here is ALREADY classified `specified`, so a one-hop rule su
- **U52__audit-037** [major, conf 92, L3] `PhysProof/Targets/MassGapFromOS.lean:575-655 (os_reconstruction_with_mass_gap_unconditional)` · **confirmed** / partially / fix_ok  
  The `_unconditional` companion's `os : OSTheory` and `hgap : os.hasMassGap Δ` binders are decorative: the conclusion `∃ H qft, qft.isNontrivial ∧ ∃ Δ', 0 < Δ' ∧ qft.hasMassGap Δ'`   
  ↳ evidence: sed -n 613,619p MassGapFromOS.lean (statement — no `os` in conclusion); :630-632 `obtain ⟨H, hnag, hips, hcs, qft, hnt, hgap', _htie⟩` then `exact ⟨H, hnag, hips, hcs, qft, hnt, Δ, hΔ, hgap'⟩` (tie dr  
  ↳ fix: L3 statement strengthening (preserves and increases strength): add the third conjunct `∧ OSReconstructionTwoPointTie os qft` to the conclusion of `os_reconstruction_with_  
  ↳ **verifier:** Confirmed; this is the second-strongest finding in the unit. handled=partially, and the finding should say so: the CLASS is documented at the axiom itself -- Reconstruction.lean:1659-1669 records 'Two auditors independently found that [the axiom] bound its OS 
- **U52__audit-042** [major, conf 95, L1] `PhysProof/Targets/NeuralVerification.lean:1113-1127 (post-neural_extends_bf_gap_detection comme` · **confirmed** / novel / fix_needs_change  
  The file narrates the multivariate UAT as 'closed via Mathlib-debt axiom `multivariate_UAT_relu_mlp_certified`' in two places, but that declaration is now a THEOREM (`theorem multi  
  ↳ evidence: grep -n 'multivariate_UAT_relu_mlp_certified' PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean → :5625 `theorem multivariate_UAT_relu_mlp_certified`, :380 'as a theorem, retiring'; se  
  ↳ fix: L1: rewrite both comments to 'multivariate UAT proved in-house (NeuralApproximation.lean, theorem multivariate_UAT_relu_mlp_certified)'; in the `_split` docstring say 'th  
  ↳ **verifier:** Confirmed and worth landing -- an under-claim on a retired axiom is exactly the direction the 2026-08-06 audit called dominant. Two corrections. (1) Scope: NeuralApproximation.lean:358 ALSO still calls it 'a single principled Mathlib-debt axiom', so the drift 
- **U52__audit-043** [major, conf 93, L3] `PhysProof/Targets/NeuralVerification.lean:1157-1205 (neural_simulation_thesis), :1230-1258 (neu` · **confirmed** / already_handled / fix_needs_change  
  Two headline theorems ('**The Neural Simulation Thesis.**', '**The Neural Yang-Mills Gap Bound.**') are, by their own docstrings, warrant-empty: `neural_simulation_thesis` has a pl  
  ↳ evidence: sed -n 1157,1205p and 1230,1258p; probe: `#print axioms PhysProof.neural_simulation_thesis` → [propext, Classical.choice, Quot.sound]; same for neural_yangmills_gap_bound; python3 -c over .sorry-db sh  
  ↳ fix: L3: (a) `neural_yangmills_gap_bound`: keep the type honest by making the conclusion at least `∃ Δ, HasMassGap Ham hsa E Δ ∧ δ ≤ Δ` (then it is a transparent conditional-f  
  ↳ **verifier:** Reframe as a TRACKING gap, which is the part that genuinely survives and which I verified independently: neither name appears anywhere in .sorry-db or .conditional-form-report.json, so two self-declared conditional-form headline theorems sit outside all six ho
- **U52__audit-047** [major, conf 90, L2] `PhysProof/Targets/ItFromBitBridge.lean:446-472 (axiom mathlib_debt_spectralMeasure_vanishes_off` · **partially** / novel / fix_needs_change  
  (a) The axiom's retirement plan is 'When Mathlib gains the full spectral theorem for unbounded self-adjoint operators … this axiom becomes a theorem' — wait-on-Mathlib framing the   
  ↳ evidence: sed -n 446,472p ItFromBitBridge.lean; census carriers: PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum → [bit_implies_it_unconditional]; RMKSpectralConstruction.lean:3504-3509 statement `  
  ↳ fix: L2/L3: add `bit_implies_it_unconditionalB` over `SpectralMeasureB T hsa` whose vanishing-off-spectrum step is a HYPOTHESIS `hvanish : ∀ S, MeasurableSet S → Disjoint S σ(  
  ↳ **verifier:** Keep (a) and (b), which are the substance and are correctly scoped; note the finding also mis-locates the in-house file (Analysis/SpectralTheory/, not Analysis/UnboundedOperator/). Correct (c): the docstring 'above' -> 'removed s269' fix stands, but DROP 'purg
- **U52__audit-049** [major, conf 88, L2] `PhysProof/Targets/ItFromBitUAT.lean:142-160 (structure DigitalEncoding), :186-206 (it_from_bit_` · **confirmed** / partially / fix_ok  
  The module's thesis — 'the It is approximated by Bits (finite MLP parameters)', 'every computable continuous observable is digital', 'each such observable *is* a finite string of M  
  ↳ evidence: sed -n 142-160p (field types over ℝ); header :9-11 and :246-256 prose; grep -rln 'Targets.ItFromBitUAT' PhysProof --include='*.lean' → no importers; NeuralVerification.lean imports DigitalPhysicsBoots  
  ↳ fix: L2 (new decls, no weakening): add `structure DigitalEncodingQ` (weights in ℚ) + `instance : Countable DigitalEncodingQ` + `DigitalEncodingQ.toReal` + `it_from_bit_uat_rat  
  ↳ **verifier:** Confirmed; handled=partially because the structure's own docstring at :159-160 already hedges ('For any chosen numerical precision, each field is a finite array of floating-point numbers, i.e. a finite bit-string') -- the gap is that neither the Lean statement
- **U52__audit-053** [major, conf 82, L3] `PhysProof/Targets/MassGapFromOS.lean:519-540 (ym_os_has_mass_gap), :575-655 (os_reconstruction_` · **confirmed** / novel / fix_ok  
  `OSTheory.hasMassGap os Δ` requires a kernel `K : ℝ⁸ → ℝ` with `os.schwingerFn 2 f = ∫ p, K p * f p` for ALL `f` and a POINTWISE bound `∀ x y, |K (combinePoints x y)| ≤ C · exp(−Δ|  
  ↳ evidence: sed -n 660,668p OsterwalderSchrader.lean; `ym_os_has_mass_gap` witnesses `K := fun _ => 0` (MassGapFromOS.lean:531); free 4D covariance C_m(x) = m K₁(m|x|)/(4π²|x|) → ∞ as |x| → 0 (Glimm–Jaffe §7.1; O  
  ↳ fix: L3 (statement change in OsterwalderSchrader.lean, other unit; consumers here): restate as `hasMassGapSmeared os Δ := 0 < Δ ∧ ∃ C, ∀ s ≥ 1, ∀ f g supported in the unit-tim  
  ↳ **verifier:** Confirmed, and I would keep it at major -- this is the Euclidean-side gap predicate the ENTIRE OS road in this unit accepts as input, so 'the only OSTheory that satisfies it is one with a bounded S_2 kernel' is a statement-level finding about the Clay target, 

### U53__audit — 25 findings (1 critical, 9 major, 12 minor, 3 enhancement)

- **U53__audit-017** [critical, conf 85, L3] `PhysProof/Targets/YangMillsMassGap.lean:454-470 constructive_yang_mills_existence_axiom (conclu` · **confirmed** / novel / fix_ok  
  The Clay capstone's classical-limit conjunct is unsatisfiable by every physical Wightman theory, including the free field this file uses as its sanity check. `schwingerDysonConditi  
  ↳ evidence: WightmanAxioms.lean:871-878: `@inner ℂ H _ qft.vacuum (qft.fieldMap i Df (qft.fieldMap i g vac) : H) = -Complex.I * ((∫ x, f x * g x : ℝ) : ℂ)`; :813-816 docstring conflates 'the 2-point Wightman func  
  ↳ fix: L3 (statement change, propose-wait; cross-module with WightmanAxioms.lean). Preserve strength by restating SD as a relation that IS true of physical theories: either (a)   
  ↳ **verifier:** Confirmed, severity critical, L3 correct. Three corrections. (1) SCOPE, stated precisely: this is a WITNESS-DEPTH defect (docs/WITNESS-DEPTH.md), not a kernel refutation -- the conjunct is unsatisfiable by any theory whose two-point function is translation-cov
- **U53__audit-001** [major, conf 90, L3] `PhysProof/Targets/PregeometryTarget.lean:455 the_bootstrap_unconditional; :482 universe_bit_cou` · **confirmed** / novel / fix_ok  
  Three floor-witness companions are classified proof_kind=genuine in .sorry-db while satisfying the project's own inhabitation-only definition verbatim; their three siblings with th  
  ↳ evidence: `the_bootstrap_unconditional : ∃ (kT_ln2 : ℝ), 0 < kT_ln2 := ⟨1, one_pos⟩` (line 455-457); `universe_bit_count_bound_unconditional` witnessed at R=E=G=1, S=A=0 (line 485); `pregeometry_thesis_uncondit  
  ↳ fix: Add the three names to .inhabitation-only.json (Bucket C, same reason text as their siblings: 'floor witness 1 / R=E=G=1,S=A=0 / conjunction of floor companions; s647 VAC  
  ↳ **verifier:** Confirmed as stated, severity major. Two refinements for the proposal. (1) The reason text for `pregeometry_thesis_unconditional` must cite COMPOSITION, not a witness: its first conjunct is a forall over every CausalSet, so it inherits inhabitation-only status
- **U53__audit-004** [major, conf 92, L1] `PhysProof/Targets/RiemannHypothesis.lean:383-450 BerryKeatingOperatorExistenceProperty / berry_` · **confirmed** / partially / fix_ok  
  The axiom's only remaining content is the Riemann Hypothesis itself, and its registered retirement plan cannot retire it. The property is `∃ H … (bk : BerryKeatingOperator H), ∀ z   
  ↳ evidence: RiemannHypothesis.lean:383-387 (property definition, critical-line conjunct); :829-833 `berryKeatingOperator_exists_diagonal` proves the five-binder prefix with closure {propext, Classical.choice, Quo  
  ↳ fix: L1 docstring/registry correction (no statement change): (a) rewrite the MathLibDebt.lean entry to state that the axiom is RH-equivalent modulo `berryKeatingOperator_exist  
  ↳ **verifier:** Confirmed; keep severity major but restate the headline so it does not over-claim novelty: the RH-equivalence is the file's own s711 position; the DEFECT is that MathLibDebt.lean:433-449 and the axiom docstring at :404-419 still narrate the pre-s711 'operator 
- **U53__audit-005** [major, conf 88, L3] `PhysProof/Targets/RiemannHypothesis.lean:524-534 berryKeatingConjecture_unconditional (tags mil` · **confirmed** / partially / fix_needs_change  
  A capstone-tagged theorem is deliberately kept axiom-dependent although its exact statement has a pure-kernel proof in the same file: `berryKeatingOperator_exists_diagonal` (line 8  
  ↳ evidence: .axiom-closure-census.json impure: PhysProof.RiemannHypothesis.berryKeatingConjecture_unconditional → ['berry_keating_operator_existence_axiom']; berryKeatingOperator_exists_diagonal absent (pure). Li  
  ↳ fix: L1: replace the body with `berryKeatingOperator_exists_diagonal` (or `exact` it), keep the lineage narrative in the docstring; the classifier then records genuine and the  
  ↳ **verifier:** Downgrade severity major -> minor and re-categorise from 'under-claim' to 'available-strengthening + mis-scoped tag'. THE FIX AS WRITTEN DOES NOT COMPILE: `berryKeatingConjecture_unconditional` is at line 524 and `berryKeatingOperator_exists_diagonal` at line 
- **U53__audit-009** [major, conf 92, L3] `PhysProof/Targets/SpectralGapUndecidability.lean:995-1007 spectral_gap_halting_reduction_uncond` · **confirmed** / partially / fix_ok  
  A capstone-tagged theorem whose entire warrant is three axioms is classified `genuine`. Its body is `obtain ⟨encode, hcomp, hhalt⟩ := cubittPerezWolfEncodingProperty; exact ⟨encode  
  ↳ evidence: .sorry-db: spectral_gap_halting_reduction_unconditional done genuine ['capstone','honest-unconditional']; berryKeatingConjecture_unconditional done axiom_discharged; yang_mills_existence_and_mass_gap_  
  ↳ fix: L3 (taxonomy): reclassify to axiom_discharged (transitive) in .sorry-db, matching the s797 rule; extend detect-conclusion-defeq-axiom.py's obtain_rebuild_transitive mode   
  ↳ **verifier:** Confirmed, severity major, L3 correct. Strengthen the ask with two facts the finder did not have: (1) the detector fix is a two-line change at scripts/detect-conclusion-defeq-axiom.py:346-348 -- extend `ad_theorems` (or add a pre-pass) so a theorem whose body 
- **U53__audit-010** [major, conf 90, L3] `PhysProof/Targets/SpectralGapUndecidability.lean:840-843 cubitt_perez_wolf_encoding_halting (an` · **confirmed** / partially / fix_ok  
  The axiom asserts the mirror image of the theorem it cites: CPW Theorem 1 (arXiv:1502.04573) is halts ⇒ GAPPED (γ ≥ 1) / does-not-halt ⇒ gapless, while the axiom states `(eval c 0)  
  ↳ evidence: .proposals.json: prop-2026-08-09-001 status open ('Flip the CPW halting axiom to match Theorem 1: the direction is inverted relative to the cited paper'). SpectralGapUndecidability.lean:773 '⚠ THE DIR  
  ↳ fix: Execute prop-2026-08-09-001 (L3, statement change, ~12 sites across 3 files): restate the axiom as `(eval c 0).Dom ↔ (encode c).hasSpectralGap`, rename the Path-β lemmas   
  ↳ **verifier:** Confirmed. Re-frame the headline as 'prop-2026-08-09-001 is 4 weeks open AND its s803 level-1 containment did not reach the mirrors' -- that is the finding, and it is a second instance of open prop-2026-08-12-012 ('the correction reached the declaration and no
- **U53__audit-011** [major, conf 95, L1] `PhysProof/Targets/SpectralGapUndecidability.lean:148-178 REFERENCES block (entries 'Standard co` · **partially** / novel / fix_ok  
  Five REFERENCES entries bind generic in-file phrases to unrelated papers, with the wrong papers' own abstracts pasted in: 'Standard computability theory' → arXiv hep-th/0201092 (ab  
  ↳ evidence: SpectralGapUndecidability.lean:151-152 'arxiv: hep-th/0201092v1 / abstract: We show the Standard Model and SuperString Theories can be naturally based on a Quantum Computer foundation'; :168-169 'arxi  
  ↳ fix: L1: delete the five mis-resolved entries or replace them with real references (Kronecker/Hermitian: Horn & Johnson, Topics in Matrix Analysis §4.2; computability: Soare o  
  ↳ **verifier:** Confirmed for three entries, partially for two; keep severity major (a fabricated literature basis in the file's own REFERENCES block is an honesty defect even in a comment). Restate as: three entries carry a foreign paper's abstract; two carry a bare DOI with
- **U53__audit-012** [major, conf 95, L1] `PhysProof/Targets/SpectralGapHierarchy.lean:114-127 REFERENCES block (Ashcroft & Mermin; Wilson` · **confirmed** / novel / fix_ok  
  'Wilson 1974, Confinement of Quarks, Phys. Rev. D 10: 2445' is bound to doi 10.1007/978-1-349-02417-9, arXiv 1412.1355 and an abstract about 'active region tilt angles … magnetic f  
  ↳ evidence: SpectralGapHierarchy.lean:120-127: 'PAPER: Wilson 1974 / url: https://doi.org/10.1103/PhysRevD.10.2445 / doi: 10.1007/978-1-349-02417-9 / arxiv: 1412.1355v1 / abstract: The study of active region tilt  
  ↳ fix: L1: set Wilson 1974 doi to 10.1103/PhysRevD.10.2445 and delete the arxiv/abstract/open_access lines; drop the Science-review DOI from Ashcroft & Mermin (use ISBN 978-0030  
  ↳ **verifier:** Confirmed, severity major, L1 correct, confidence raise 95 -> 99 (both DOIs machine-resolved this session). Two additions to the fix: (1) the `url:` line on the Wilson entry is already correct (10.1103/PhysRevD.10.2445), so the edit is to make `doi:` match `ur
- **U53__audit-018** [major, conf 92, L3] `PhysProof/Targets/YangMillsMassGap.lean:687-705 yang_mills_3d_mass_gap and :717-756 yang_mills_` · **confirmed** / partially / fix_ok  
  The '3D' theorems are stated over FOUR-dimensional Minkowski space: `WightmanTheory` is built on `MinkowskiSpace := Fin 4 → ℝ` (PoincareGroup.lean:130), `SchwartzSpace4`, and the ℝ  
  ↳ evidence: PoincareGroup.lean:130 `abbrev MinkowskiSpace := Fin 4 → ℝ`; YangMillsMassGap.lean:720-726 statement mentions no dimension; :732 `set os : OSTheory := trivialOSTheory`; :751-753 axiom application; .re  
  ↳ fix: L3 (statement change, propose-wait): either (a) rename both to `yang_mills_existence_and_gap_from_OS[_unconditional]` and rewrite the docstrings to say what is proved (4D  
  ↳ **verifier:** Confirmed, severity major, L3 correct. Corrections: (1) cite .inhabitation-only.json's `Wightman_to_OS` entry as the precedent for the registry addition, not the .refused-escapes.json `Wightman_massGap_implies_OS_massGap` note -- that note refuses an adjacent 
- **U53__audit-019** [major, conf 80, L1] `PhysProof/Targets/YangMillsMassGap.lean:100, :163-164 (NARRATIVE), :322-323 (KNOWN PARTIAL RESU` · **confirmed** / novel / fix_ok  
  The file repeatedly asserts that the 3D Yang–Mills mass gap is a proved theorem — 'mass gap in 3D (known, not formalized)', 'established by Magnen, Rivasseau, and Seneor in 1993',   
  ↳ evidence: YangMillsMassGap.lean:100 '`yang_mills_3d_mass_gap` -- mass gap in 3D (known, not formalized)'; :163-164 'established by Magnen, Rivasseau, and Seneor in 1993 but never formalized'; :322-323 'Yang-Mil  
  ↳ fix: L1: rewrite every '3D mass gap is known/proved' sentence to the honest state ('the 3D mass gap is expected on physical grounds and supported by lattice data but has no ri  
  ↳ **verifier:** Confirmed; raise confidence 80 -> 95 (MRS and Clay DOIs machine-resolved) and keep severity major -- 'a Millennium-problem file asserts an unproved result is proved, five times, and cites a predatory-journal "solution" as the problem statement' is the sharpest

### U54__audit — 14 findings (3 major, 10 minor, 1 enhancement)

- **U54__audit-001** [major, conf 95, L1] `PhysProof/Util/AssertNotVacuous.lean:117-130 (isVacuous), comment at :128-130` · **confirmed** / novel / fix_needs_change  
  The in-code comment at :128 says the post-`whnf` branch catches a "reflexive relation revealed only after `whnf` (e.g. a `def`-wrapped `Eq`)". That is true only for `Eq`/`Iff`/`HEq  
  ↳ evidence: Probe /tmp/.../agents/U54/probe1.lean (run: `lake env lean probe1.lean`). `theorem c_refl_le (n : Nat) : n ≤ n := Nat.le_refl n; assert_not_vacuous c_refl_le` FIRES (error at :13). But `def MyLe (n :   
  ↳ fix: In `reflexiveArgs?` add the post-whnf concrete forms alongside the class projections — at minimum ``Nat.le``, ``Nat.lt`` is excluded by design, plus `Set.Subset`/`HasSubs  
  ↳ **verifier:** Same defect and location. Corrected repair: in `isVacuous`, before falling through to `whnf`, iterate `Lean.Meta.unfoldDefinition?` with bounded fuel (say 8 steps), running `reflexiveArgs?` + syntactic `a == b` after each single delta step. That unfolds a user
- **U54__audit-004** [major, conf 97, L1] `PhysProof/Util/AssertNotAxiom.lean:101-122 (assert_not_axiom_matching) — mechanism; live rot at` · **confirmed** / novel / fix_needs_change  
  13 live `assert_not_axiom_matching` pins name axioms that NO LONGER EXIST in the environment (`PhysProof.horizontalLift_ode_existence`, `PhysProof.horizontalLift_ode_uniqueness`, d  
  ↳ evidence: Probe /tmp/.../agents/U54/probe3.lean (`import PhysProof` + an env scan over `ConstantInfo.axiomInfo`): `AXIOM-EXISTS PhysProof.horizontalLift_ode_existence => 0 : []`, `AXIOM-EXISTS PhysProof.horizon  
  ↳ fix: Two parts, both in-unit. (1) MECHANISM: give `assert_not_axiom_matching` the built-in positive control its sibling in the same directory already has — `AxiomCarriers.lean  
  ↳ **verifier:** Same defect. Fix part (1) -- add a matched-nothing scan to `assert_not_axiom_matching` emitting `logWarning`, NOT `throwError` -- is correct and its stated reason checks out: SpectralGeneralCaseAudit.lean:112-120 documents 25 `"PhysProof.spectral_theorem_axiom
- **U54__audit-011** [major, conf 88, L1] `PhysProof/Util/AssertNotVacuous.lean:197-198 + :210 (`_anv_real` positive control) vs PhysProof` · **confirmed** / already_handled / fix_needs_change  
  The guard's own calibration fixture certifies as NON-vacuous exactly the statement shape the project elsewhere flags as vacuous. `_anv_real : ∃ n : Nat, 0 < n := ⟨1, Nat.zero_lt_on  
  ↳ evidence: PhysProof/Util/AssertNotVacuous.lean:197-198,210 vs PregeometryTarget.lean:437-462 (docstring '⚠ VACUITY (flagged s647 audit)') and :471-489. Probe probe1.lean confirms `assert_not_vacuous` passes on   
  ↳ fix: Two steps, both L1 within this unit. (a) Retire `_anv_real` as the positive control and replace it with a fixture whose witness is genuinely constrained — e.g. `_anv_real  
  ↳ **verifier:** Reduce to the genuinely novel increment, which is real and worth an L1 edit: `_anv_real`'s docstring makes a POSITIVE assertion ('A real, non-vacuous statement') about a member of the class the same file admits it cannot see 90 lines later. A scope admission a

### U55__audit — 27 findings (4 critical, 8 major, 13 minor, 2 enhancement)

- **U55__audit-012** [critical, conf 93, L3] `PhysProof/Validation/HeisenbergMetrologyTest.lean:~330 nagata_four_photon_visibility (and the @` · **confirmed** / novel / fix_ok  
  The recorded four-photon NOON visibility is WRONG. The file records V = 0.82 +- 0.06; Nagata et al. 2007 report V = 91 +- 6 %. The uncertainty matches exactly, so this is a central  
  ↳ evidence: Primary source, arXiv:0708.1385v2 p.3 (pdftotext, verbatim): 'Finally we input the state |22>_ab and observe the rate of detecting 3 photons in mode e and 1 photon in mode f, as described above; again  
  ↳ fix: Set `value := 91 / 100` (uncertainty already correct at 6/100), update the @experiment YAML row (`value: 0.91`), and update every docstring that quotes '0.82'. This is a   
  ↳ **verifier:** Fix correct and must land jointly with -013, as the finding says. Blast radius beyond the finding's list: the @dashboard desc (:9) and relevance (:10) both recite 'V = 0.82 ± 0.06', the module header (:105, :144, :164) recites it three more times, and the @exp
- **U55__audit-013** [critical, conf 94, L3] `PhysProof/Validation/HeisenbergMetrologyTest.lean: the `1/sqrt 2` threshold, used at the @exper` · **confirmed** / novel / fix_ok  
  The visibility threshold this file uses for BEATING THE SQL AT N=4 -- `1/sqrt 2` ~ 0.7071 -- is the paper's TWO-photon threshold, not its four-photon one. Nagata et al. give the ge  
  ↳ evidence: Primary source, arXiv:0708.1385v2 p.2 (pdftotext, verbatim): 'the SQL is beaten for experimentally achieved visibilities above the threshold Vth = 1/sqrt(eta_i N) (cf. [11]). In our case (eta_i = 3/8,  
  ↳ fix: Land jointly with U55__audit-012. (1) Add `noncomputable def nagataSqlThresholdN4 : R := Real.sqrt (2/3)` with the derivation `1/sqrt(eta_i*N)` at eta_i = 3/8, N = 4 spel  
  ↳ **verifier:** Fix correct on all five points and correctly sequenced with -012. Point (5) verified independently: the paper's intrinsic efficiency is ηi = 3/8; the repo docstring at :331-333 says 'The N=4 four-photon detection efficiency was η = 3/4', and 3/4 appears nowher
- **U55__audit-015** [critical, conf 92, L3] `PhysProof/Validation/InformationEngineTest.lean:~225 toyabe_info_engine_work_ratio (+ its @expe` · **confirmed** / novel / fix_ok  
  QUANTITY CONFLATION. The record is declared as 'extracted work per feedback cycle normalised to the thermal energy kT, central value W / kT ~ 0.28' (unit field: 'dimensionless rati  
  ↳ evidence: Primary source arXiv:1009.5287 (Toyabe, Sagawa, Ueda, Muneyuki, Sano, Nat. Phys. 6, 988), verbatim via pdftotext: 'In our system, for the shortest feedback delay (eps = 1.1 ms), p, I, and <dF - W> wer  
  ↳ fix: Split the conflated quantity into the two records the paper actually supports, both cited to the same sentence: (a) `toyabe_info_engine_work_kT` with `value := 62/1000` (  
  ↳ **verifier:** Fix correct and well-shaped (three records, each cited to the same sentence, with the theorems re-keyed to the ceiling that actually applies). Note it interlocks with -025: the ±0.04 and the ln-2-vs-nats confusion are the same convention error surfacing numeri
- **U55__audit-019** [critical, conf 95, L3] `PhysProof/Validation/PageWoottersTimeEmergenceTest.lean -- the two Measurement names and docstr` · **confirmed** / novel / fix_needs_change  
  THE TWO OBSERVER ROLES ARE INVERTED THROUGHOUT. The file states that the INTERNAL observer sees the state as stationary and the EXTERNAL observer sees the evolution. Moreva et al.   
  ↳ evidence: Primary source arXiv:1310.4691 (Moreva, Brida, Gramegna, Giovannetti, Maccone, Genovese, PRA 89, 052122), abstract, verbatim via pdftotext: 'an "internal" observer that becomes correlated with the clo  
  ↳ fix: Swap the labels everywhere, keeping the numbers where they are: rename `moreva_2014_external_visibility` -> `moreva_2014_internal_visibility` (the internal observer's con  
  ↳ **verifier:** Fix is right in substance but its blast radius is understated in two ways. (1) 'The Lean theorems … survive the rename unchanged' is false outside this file: PhysProof/Foundations/InformationThermodynamics/ThermoTriangle.lean references `moreva_2014_external_v
- **U55__audit-006** [major, conf 97, L1] `PhysProof/Validation/CrossValidation.lean:36 (module header '### Agreement (interval overlap)')` · **confirmed** / novel / fix_ok  
  Two surviving docstring sites still assert the exact claim the s797 audit RETRACTED: that the three glueball states 0++/2++/0-+ have PAIRWISE DISJOINT mass intervals ('the LQCD spe  
  ↳ evidence: Header line 36: '- `glueball_spectrum_resolved`    : glueball spectrum 0++ < 2++ < 0-+ has pairwise disjoint mass intervals' -- filed under the heading '### Agreement (interval overlap)'. Long-chain d  
  ↳ fix: Rewrite both sites to the s797 shape, e.g. header: '- `glueball_spectrum_resolved` : the 0++ ground state (THE MASS GAP) is interval-disjoint from both excited states; th  
  ↳ **verifier:** Fix correct and docstring-only. Add one site the finding did not list: step 5 of the same long-chain docstring (:347-349) says 'four different cross-validation relationships (overlap, disjoint, disjoint, disjoint)' — the fourth is now overlap+disjoint+disjoint
- **U55__audit-009** [major, conf 96, L3] `PhysProof/Validation/EmpiricalDischarge.lean:~190 (structure EmpiricalDischarge, fields `slackF` · **confirmed** / novel / fix_ok  
  The fourth anti-degeneracy field of the EmpiricalDischarge certificate imposes NO constraint. `slackFactor : Q` is a FIELD of the same structure, freely chosen by whoever builds th  
  ↳ evidence: Lean probe (compiles clean, pure kernel): built a certificate over the module's own `demoMeasurement` (0.20 uncertainty) with window [-10^9, 10^9] -- 5e9 times the 2-sigma width -- by setting `slackFa  
  ↳ fix: Promote slackFactor out of the fields into a structure PARAMETER so it is visible in every certificate's TYPE and cannot be tuned invisibly: `structure EmpiricalDischarge  
  ↳ **verifier:** Fix correct and strengthening — promoting slackFactor to a structure parameter makes every certificate's slack machine-visible in its type and greppable. Flag the blast radius: the four consumer defs and any `#check`/`assert_*` lines naming their types move wi
- **U55__audit-010** [major, conf 93, L1] `PhysProof/Validation/ExpositionChannelTest.lean:11 (@dashboard desc), NARRATIVE ('THE RESULT'),` · **confirmed** / novel / fix_ok  
  The file's headline rhetorical claim -- that the two proxies are INDEPENDENT and 'share no input data', which is what makes their 1.2-point agreement 'the strongest single fact in   
  ↳ evidence: scripts/exposition-channel.py `measure()`, lines ~210-240: `decls = extract_declarations(LEAN_DIR)` runs once; then per file `if proxy == 'attempts': usable = [i for i in items if i['attempts'] > 0] .  
  ↳ fix: Downgrade the independence claim to what is true, in all four sites: 'the two proxies share their apparent-difficulty profile `a` (docstring characters) and differ only i  
  ↳ **verifier:** Fix correct — prose only, no theorem touched, L1. Add the @dashboard desc at line 10 as a fifth site (the finding lists four). The suggested third-`a` experiment is the right way to earn the current wording rather than retreat from it.
- **U55__audit-014** [major, conf 80, L3] `PhysProof/Validation/HeisenbergMetrologyTest.lean:~350 nagata_phase_sensitivity_multiple (and t` · **confirmed** / novel / fix_ok  
  The datum 'Nagata 2007 phase-sensitivity multiple of SQL = 1.3 +- 0.1' does not appear in the cited paper. The full text of arXiv:0708.1385v2 contains no statement of a phase sensi  
  ↳ evidence: `pdftotext nagata.pdf | grep -n '1\.3\|sensitivit'` over the primary source returns exactly 7 lines: 'phase super-sensitivity [8, 11]', 'phase super-sensitivity, or beating the SQL, is the most', 'sho  
  ↳ fix: Verify against the published Science 316, 726 (2007) text -- the arXiv v2 postdates publication, so absence there is strong but not conclusive. If the number is not in th  
  ↳ **verifier:** Fix correct, and the finding's own hedge (check the published Science 316, 726 text before deleting) is the right order of operations — keep confidence at 80 until that check. If deletion follows, the blast radius is larger than the finding states: `nagata_pha
- **U55__audit-016** [major, conf 88, L3] `PhysProof/Validation/InformationEngineTest.lean:~240 koski_set_demon_work_ratio (+ its @experim` · **confirmed** / novel / fix_ok  
  The recorded Koski 2014 work extraction, W/kT = 0.30 +- 0.15, excludes the value the paper actually reports. Koski et al. state that in the low-error regime the average extracted w  
  ↳ evidence: Primary source arXiv:1405.1272 (Koski, Maisi, Sagawa, Pekola, PRL 113, 030601), verbatim via pdftotext: 'As one approaches the low-error regime, the incidences of incorrect feedback response become in  
  ↳ fix: Set `value := 4852/10000` (or, better, record it in the paper's own units as a fraction of kT ln 2: a `koski_work_fraction_of_szilard := 7/10` record, which is the number  
  ↳ **verifier:** Fix correct, and the finding is right that the ln-2-fraction form (`koski_work_fraction_of_szilard := 7/10` plus a derived bracket off Real.log_two_gt_d9/lt_d9) is the better record, because 0.7 is the number the paper actually prints. Also right that `experim
- **U55__audit-017** [major, conf 88, L3] `PhysProof/Validation/InformationTheoryBenchmarksTest.lean: @experiment row `shannon_hartley_v92` · **confirmed** / novel / fix_ok  
  The recorded datum VIOLATES the theorem it is filed as confirming, and the band was widened by 30 % to make it pass. Shannon-Hartley is a theorem: measured rate / capacity <= 1. Th  
  ↳ evidence: In-repo: `value := 106 / 100`, `uncertainty := 10 / 100`; instance `theoreticalBound := Set.Icc 0 (13 / 10)`; YAML `theory_bound: "[0, 1.3]"`, `pass: true`. The file's own arithmetic: C = 3000*log2(1+  
  ↳ fix: Adopt the COVibrationTest idiom, which preserves both facts and weakens nothing: (1) keep the datum; (2) add `theorem shannon_v92_ratio_not_consistent_with_awgn_ceiling :  
  ↳ **verifier:** Fix correct; steps (2) and (3) are the load-bearing ones and neither weakens anything. Downgrade severity major → minor/moderate for the reason above. Step (4) ('set the YAML pass: honestly') should be read as pass-against-the-AWGN-bound, not a blanket flip, o
- **U55__audit-018** [major, conf 87, L3] `PhysProof/Validation/InformationTheoryBenchmarksTest.lean:~285 micius_qkd_rate_ratio (+ its @ex` · **confirmed** / novel / fix_ok  
  On the file's OWN stated units the recorded Micius ratio is wrong, and its provenance is not recorded. The docstring defines the denominator as the Lo-Chau ceiling 'R_max ~ 0.825 b  
  ↳ evidence: Primary source arXiv:1707.00542 (Liao et al., Nature 549, 43), verbatim via pdftotext: 'the ground station collected 3,551,136 detection events, and thereof 1,671,072 bits of sifted keys (see Fig. 3b)  
  ↳ fix: Record the two source integers as their own facts so the ratio is reproducible rather than asserted -- `def micius_sifted_bits : Q := 1671072` and `def micius_secure_bits  
  ↳ **verifier:** Fix correct. The stronger of the two branches is the one that records `micius_sifted_bits`/`micius_secure_bits` as their own cited facts and proves `micius_ratio_matches_derived` in the file's existing `shannon_ratio_matches_derived` idiom — that converts an u
- **U55__audit-020** [major, conf 90, L3] `PhysProof/Validation/PageWoottersTimeEmergenceTest.lean:~215 moreva_2014_internal_stationarity_` · **confirmed** / novel / fix_ok  
  Neither Moreva literal has a source in the cited paper, and the fidelity's REFERENT is misdescribed. The docstring says the 0.95 is the 'fidelity with a fully-mixed (time-independe  
  ↳ evidence: Primary source arXiv:1310.4691, Fig. 3 caption verbatim: '(b) Super-observer mode: plot of the conditional fidelity between the tomographic reconstructed state and the theoretical initial state |Psi>   
  ↳ fix: Correct the fidelity docstring to what Fig. 3b measures (overlap of the reconstructed ququart state with the theoretical entangled |Psi>, conditioned on the BS port -- i.  
  ↳ **verifier:** Fix correct; branch (a) (cite the figure and panel, and say the paper prints no numeral) is the project's existing honest idiom and preserves the benchmark. The finding is right that this record's provenance carries beyond the file — it is the info-thermo Tetr

### U55__empirical — 13 findings (6 major, 5 minor, 2 enhancement)

- **U55__empirical-001** [major, conf 92, L3] `PhysProof/Validation/InformationTheoryBenchmarksTest.lean:262-270 `holevo_qubit_bound`` · **confirmed** / novel / fix_ok  
  The record's DOI 10.1103/PhysRevLett.121.020503 ('Roccia et al., PRL 121, 020503 (2018)') does not exist, so the datum `1 +- 0.02 bits per qubit` is traceable to no published sourc  
  ↳ evidence: curl -s -o /dev/null -w '%{http_code}' https://api.crossref.org/works/10.1103/PhysRevLett.121.020503 -> 404; curl -I https://doi.org/10.1103/PhysRevLett.121.020503 -> 404; CrossRef bibliographic query  
  ↳ fix: Replace the citation with a real Holevo-saturation experiment (e.g. a superdense-coding or single-qubit classical-capacity measurement with a resolvable DOI) and transcri  
  ↳ **verifier:** Two corrections to the evidence, neither weakening the finding. (1) A Roccia PRL 121 paper DOES exist -- 10.1103/physrevlett.121.160602, Mancino/Cavina/De Pasquale/Sbroscia/.../Roccia, 'Geometrical Bounds on Irreversibility in Open Quantum Systems' -- so the r
- **U55__empirical-002** [major, conf 90, L3] `PhysProof/Validation/InformationEngineTest.lean:224-233 `toyabe_info_engine_work_ratio`; :266-2` · **confirmed** / novel / fix_needs_change  
  The record encodes Toyabe et al. 2010's '28%' as `W/kT = 0.28` ('extracted work per feedback cycle normalised to kT'), but in the paper 28% is the conversion EFFICIENCY <dF-W>/(k_B  
  ↳ evidence: arXiv:1009.5287v2 (Toyabe et al.) text, extracted via pdftotext: 'for the shortest feedback delay (eps = 1.1 ms), p, I, and <dF - W> were 0.059, 0.22, and 0.062 k_B T, respectively (Fig. S9). This giv  
  ↳ fix: Re-encode: either (a) keep value 0.28 but rename/re-document the record as the efficiency <dF-W>/(kT I) with the paper's I = 0.22 and W = 0.062 kT recorded as companion ℚ  
  ↳ **verifier:** Finding stands; the fix's blast radius is incomplete and branch (a) does not resolve the defect. Under branch (b) (encode W/kT = 0.062 and test against kT*I = 0.22) THREE further declarations must be restated, none named: (i) toyabe_fraction_of_ceiling_matches
- **U55__empirical-003** [major, conf 78, L3] `PhysProof/Validation/InformationTheoryBenchmarksTest.lean:272-297 `micius_qkd_rate_ratio`` · **confirmed** / novel / fix_needs_change  
  The Micius ratio R_obs/R_max = 0.12 +- 0.03 does not follow from Liao et al. 2017's published numbers when computed consistently. The single-orbit data (19 Dec 2016) give sifted ke  
  ↳ evidence: pdftotext of arXiv:1707.00542 (Liao et al., Nature 549, 43): 'the ground station collected 3,551,136 detection events, and thereof 1,671,072 bits of sifted keys ... The sifted key rate decrease from ~  
  ↳ fix: Re-derive the datum from the same-pass totals: value 0.218 (or record final/sifted = 0.180 and the ceiling 0.825 as separate ℚ constants with an exact-ratio theorem, as C  
  ↳ **verifier:** Finding stands at the stated numbers; raise confidence from 78 to ~92 (the recomputation is exact and the paper's own per-pass totals are internally consistent). The fix omits one consumer that would break: micius_qkd_rate_ratio_value (InformationTheoryBenchma
- **U55__empirical-005** [major, conf 88, L3] `PhysProof/Validation/CollectiveComputationTest.lean:165-187 `dkfSparseCodeAccuracy`, `dkfDenseN` · **confirmed** / novel / fix_ok  
  The file describes 72 +- 8% as 'sparse subsets of 1-3 individuals predict conflict onset at 72+-8% accuracy' and 30 +- 13% as 'the dense shuffled null predictive accuracy', and 0.2  
  ↳ evidence: PMC3435159 full text (PNAS 109:14259), Results: 'On average, these combinations make up 72 +- 8% of each basis' groups, a significantly larger fraction than for bases with the same group sizes in whic  
  ↳ fix: Rename and re-document the two Measurements as 'fraction of sparse-basis groups that are socially meaningful combinations' (observed vs frequency-shuffled bases), rename   
  ↳ **verifier:** Finding stands as stated. Expanded surface list for the fix (the finding names only line 9 and the s855 note): CollectiveComputationTest.lean lines 9 (@dashboard desc), 26, 65, 84, 103 (the @experiment block's description string), 121 and 134 (@experiment disp
- **U55__empirical-008** [major, conf 80, L3] `PhysProof/Validation/InformationEngineTest.lean:235-248 `koski_set_demon_work_ratio`` · **confirmed** / novel / fix_needs_change  
  The record attributes 'W/kT ~ 0.30 with +-0.15 ... reported in PRL 113, 030601' to Koski, Maisi, Sagawa & Pekola 2014. Neither 0.30 nor 0.15 appears in that paper; the only stated   
  ↳ evidence: pdftotext of arXiv:1405.1272 (= PRL 113, 030601): 'As one approaches the low-error regime, the incidences of incorrect feedback response become increasingly rare, and the average extracted work tends   
  ↳ fix: Re-encode the datum from the source: value 0.7*ln 2 ~ 0.485 kT (or record 0.7 in units of kT ln 2, matching LandauerTest's convention) with an honest note that the paper   
  ↳ **verifier:** Finding stands; I checked every consumer at the corrected value and confirm the fix's claim that no theorem weakens, with two caveats the fix must carry. (a) One consumer is NOT named and would break: koski_set_demon_work_ratio_value (InformationEngineTest.lea
- **U55__empirical-013** [major, conf 85, L3] `PhysProof/Validation/LandauerTest.lean:176-189 `landauer_erasure_jun`; :202-208 `jun_closer_to_` · **confirmed** / novel / fix_needs_change  
  The Jun 2014 record encodes 'Q = 0.99 +- 0.04 kT ln 2'. The paper's Table I gives the asymptotic full-erasure work as 0.71 +- 0.03 kT, which in the file's kT-ln-2 units is 1.024 +-  
  ↳ evidence: pdftotext of arXiv:1408.5089 (= PRL 113, 190601), Table I: 'Asymptotic work (+-0.03) ... full erasure (p = 1): 0.71 ... TABLE I. Summary of results ... Work <W> is divided by a factor of kT. The full-  
  ↳ fix: Set `landauer_erasure_jun.value := 102/100` (or the exact 71/100 / ln 2 with a `jun_encoding_matches_derived` lock mirroring `berut_encoding_matches_derived`), keep uncer  
  ↳ **verifier:** Finding stands; the blast radius is materially incomplete and one detail is wrong. MISSING CONSUMER, and it is cross-module: PhysProof.InformationThermodynamics.triangle_numeric_hierarchy (Foundations/InformationThermodynamics/ThermoTriangle.lean:296-305) stat

### U56__audit — 15 findings (2 critical, 7 major, 5 minor, 1 enhancement)

- **U56__audit-006** [critical, conf 94, L3] `PhysProof/Validation/QuantumCloningTest.lean:373-384 (sciarrino_1to3_phase_covariant_cloning) +` · **confirmed** / novel / fix_ok  
  The recorded 'measurement' F_cov = 0.833 +- 0.02 attributed to Sciarrino & De Martini, PRA 72, 062313 (2005) is that paper's THEORETICAL value, not its measured value. The paper's   
  ↳ evidence: arXiv quant-ph/0412041 (= PRA 72, 062313) full text, section on results: 'We have obtained Fcov^{1->3}(|+>) = 0.76 +- 0.01, and Fcov^{1->3}(|H>) = 0.80 +- 0.01, to be compared with the theoretical val  
  ↳ fix: L3 (Lean statement change + public count). Either (a) re-encode the Measurement honestly with the paper's measured values -- e.g. two Measurements sciarrino_Fcov_plus = 0  
  ↳ **verifier:** Line numbers: the Measurement is at :372 (docstring :359-371), the @experiment row at :84-96, the 'Experimental tests' prose at :152-159, the Epistemic-status bullets at :186-193. Downstream declarations that move with the record: sciarrino_1to3_phase_covarian
- **U56__audit-007** [critical, conf 95, L3] `PhysProof/Validation/QuantumCloningTest.lean:352-363 (cummins_nmr_cloning_fidelity) + lines 79-` · **confirmed** / partially / fix_ok  
  The recorded 'measurement' F = 5/6 +- 0.01 attributed to Cummins, Jones et al., PRL 88, 187901 (2002) does not appear in that paper. The paper reports NO measured cloning fidelity   
  ↳ evidence: arXiv quant-ph/0111098v1 (= PRL 88, 187901) full text. grep for decimals in the whole paper returns only {0.0, 0.08, 0.1517482, 0.6633, 0.72} -- none a fidelity; the single occurrence of a fidelity is  
  ↳ fix: L3. Either drop the entry, or re-encode it as what the paper actually establishes (a qualitative universality demonstration, not a fidelity measurement) -- e.g. keep the   
  ↳ **verifier:** Line numbers: the Measurement is at :350 (docstring :343-349), the @experiment row at :71-83, the 'Experimental tests' prose at :148-153, the REFERENCES excerpt at :272-276. Add the already-handled citation to the report: the project has known this since 2026-
- **U56__audit-001** [major, conf 95, L1] `PhysProof/Validation/ParticleZooTest.lean:636 (neutron_beta_decay_Q_value)` · **confirmed** / novel / fix_ok  
  The lock theorem's own headline docstring sentence states the WRONG Q value: it says `m_n - m_p - m_e = 0.78233341 MeV` exactly, while the kernel-checked statement three lines belo  
  ↳ evidence: sed -n '634,650p' PhysProof/Validation/ParticleZooTest.lean shows line 636 `m_n - m_p - m_e = 0.78233341 MeV` exactly, line 645 `Q moved 0.78233341 -> 0.78233355931 MeV`, and the statement at line 648  
  ↳ fix: L1 docstring edit: change the line-636 sentence to `m_n - m_p - m_e = 0.78233355931 MeV` (the value the theorem actually pins). No statement change.  
  ↳ **verifier:** Location is exact. Add: the same docstring is self-correcting nine lines later (645), so the L1 edit is a one-line replacement with no ambiguity about the intended value.
- **U56__audit-002** [major, conf 93, L1] `PhysProof/Validation/ParticleZooTest.lean:616-619 (neutron_beta_decay_kinematically_open)` · **confirmed** / novel / fix_ok  
  Docstring narrates a provenance and three numbers that the file's own literals refuted in s738: it says 'From the encoded CODATA-2018-via-PDG-2024 literals: Q = 0.78233341 MeV', 'c  
  ↳ evidence: grep -n 'CODATA-2018-via-PDG-2024' ParticleZooTest.lean -> 616. Uncertainties encoded in the file: neutron 48/1e8 = 4.8e-7, proton 29/1e8 = 2.9e-7, electron 16/1e11 = 1.6e-10; sum = 7.70016e-7, not 8.  
  ↳ fix: L1 docstring edit: 'CODATA 2022 (m_p, m_e, m_n) + PDG 2024 literals', Q = 0.78233355931 MeV, combined sigma = 7.70e-7 MeV, margin ~ 1.0e6 sigma.  
  ↳ **verifier:** One arithmetic slip in the finder's EVIDENCE line: the combined 1 sigma is 7.7016e-7 MeV, not 7.70016e-7 (4.8e-7 + 2.9e-7 = 7.7e-7, plus 1.6e-10 = 7.7016e-7). The margin 1.016e6 sigma and the proposed docstring figure `7.70e-7 MeV` are both correct as written,
- **U56__audit-008** [major, conf 92, L1] `PhysProof/Validation/QuantumCloningTest.lean:185-195 ('## Epistemic status' block)` · **confirmed** / novel / fix_ok  
  The Epistemic-status block contradicts itself in adjacent bullets: bullet 2 says 'The Lamas-Linares, Cummins, and Sciarrino values are *experimental measurements* with the reported  
  ↳ evidence: sed -n '185,195p' PhysProof/Validation/QuantumCloningTest.lean. Cross-check with the struct fields: sciarrino_1to3_phase_covariant_cloning carries `experimentName := "Sciarrino 2005 ..."`, a lab in th  
  ↳ fix: L1 once 006/007 are settled: rewrite the block to state, per entry, whether the number is a cited measurement (Lamas-Linares 0.81 +- 0.01 -- verified faithful against the  
  ↳ **verifier:** Not an independent defect -- this is the prose face of 006 and 007 and should be MERGED into them rather than filed separately, or the aggregator will double-count one substitution as three. Severity as a standalone item: minor. Its value is as the place the r
- **U56__audit-009** [major, conf 90, L1] `PhysProof/Validation/QuantumCloningTest.lean:712-718 (perfect_cloning_impossible_structural_and` · **confirmed** / partially / fix_ok  
  The file's headline 'structural + empirical' bundle uses the WEAK structural half. `no_perfect_cloning_inner_preserving` quantifies over an existential whose first conjunct `forall  
  ↳ evidence: Read lines 696-718: the rintro pattern `rintro <f, hclone, hinner>; have h := hinner 1 1; simp [hclone] at h` -- the whole proof is `<1,1> = <1,1> + <1,1>` i.e. 1 = 2. The scope note at 690-695 admits  
  ↳ fix: L1: add `perfect_cloning_impossible_tensor_and_empirical` conjoining `no_perfect_cloning_tensor` with `perfect_cloning_falsified` immediately after `no_perfect_cloning_te  
  ↳ **verifier:** Severity 'major' is right only for the BUNDLE's narration, not for the theorem (which is true and scope-noted). Recommended wording for the L1 docstring addendum, since the probe settles it: 'the first conjunct determines f uniquely, so this statement is equiv
- **U56__audit-010** [major, conf 93, L3] `PhysProof/Validation/QuantumSpeedLimitDatumTest.lean:53-56, 64-65, 84-85, 102-103 (consumer + n` · **confirmed** / novel / fix_needs_change  
  `piHbarHalfJouleSeconds := (16566/10000) * 10^(-34)` is STRICTLY GREATER than pi*hbar/2, not a truncation of it. pi*hbar/2 = pi*(h/(2pi))/2 = h/4 EXACTLY, and h is SI-exact (6.6260  
  ↳ evidence: Lean probe (compiled clean, no errors) at scratchpad/agents/U56/p1.lean: `noncomputable def hSI : R := 662607015 / (10:R)^(42:N)`; `example : hSI/4 < piHbarHalfJouleSeconds := by unfold ...; norm_num`  
  ↳ fix: L3 (a constant that a public axiom is stated against). Replace the truncation with the EXACT rational: `noncomputable def piHbarHalfJouleSeconds : R := 662607015 / (4 * (  
  ↳ **verifier:** One qualification the report must carry, or it over-claims: the axiom is NOT kernel-refutable. `ArisesFromOrthogonalizingEvolution` is an uninterpreted `axiom : R -> R -> Prop`, so a model may read it as `fun _ _ => False`, leaving `OrthogonalizingEvolution` u
- **U56__audit-011** [major, conf 94, L1] `PhysProof/Validation/SolarComputeTest.lean:352-366 (sun_margin_falsifiable_on_source) and :368-` · **confirmed** / novel / fix_needs_change  
  The theorem's docstring narrates a 19-orders-of-magnitude claim three times ('the biosphere sits >= 19 OOM below the Sun's photospheric ceiling', 'refutes the 19-OOM-strength claim  
  ↳ evidence: Lean probe (compiled clean) at scratchpad/agents/U56/p2.lean: `#check @PhysProof.sun_margin_falsifiable_on_source` prints `forall rate <= 10 ^ 28, 10 ^ 17 * rate <= sunLandauerRate_ops_per_s`. The sam  
  ↳ fix: L1 (constant tightening inside an existing statement, no weakening): change `10 ^ 17` to `10 ^ 19` and `hbound : rate <= 10 ^ 28` to `rate <= 69 * 10 ^ 25` (or `10 ^ 26`)  
  ↳ **verifier:** The proposed fix is a net LOSS and should not be taken as written. Replacing `hbound : rate <= 10^28` with `rate <= 69*10^25` narrows the falsifier's data-admitting range by ~1.2 OOM, and that headroom is a deliberate design choice the file states twice (:346-
- **U56__audit-013** [major, conf 91, L1] `PhysProof/Validation/UltimateLaptopTest.lean:298-321 (above_lloyd_ceiling_falsified); prose at ` · **confirmed** / novel / fix_needs_change  
  The file's sole named Popper falsifier is stated about the THEORETICAL CEILING literal, not about any measured device. The theorem proves `NOT lloyd_2000_ultimate_ceiling_ops_per_s  
  ↳ evidence: sed -n '298,321p' PhysProof/Validation/UltimateLaptopTest.lean -- the `intro h; have hval := lloyd_2000_ultimate_ceiling_ops_per_second.value_mem_interval; ...` proof only ever touches the ceiling Mea  
  ↳ fix: L1: add `apple_m4_max_above_lloyd_ceiling_falsified : NOT apple_m4_max_2025_ops_per_second.consistentWith (Set.Ici ((55:R) * 10^49))` (and the same for commodity_laptop_2  
  ↳ **verifier:** Take only the second half of the proposed fix. Adding `apple_m4_max_above_lloyd_ceiling_falsified` would be near-content-free: `apple_m4_max_consistent_with_lloyd_ceiling` (:415-420) already proves the interval sits inside `Icc 0 (55*10^49)`, from which the pr

### U56__empirical — 13 findings (3 major, 8 minor, 2 enhancement)

- **U56__empirical-001** [major, conf 92, L3] `PhysProof/Validation/QuantumCloningTest.lean:346 sciarrino_1to3_phase_covariant_cloning (Measur` · **confirmed** / novel / fix_ok  
  The record encodes the THEORETICAL optimum F_cov(1->3)=0.833 as the EXPERIMENTAL result of Sciarrino & De Martini PRA 72, 062313 ('Reported F_cov ≈ 0.833 ± 0.02'). The paper's expe  
  ↳ evidence: pdftotext of arXiv quant-ph/0412041 (WebFetch-saved PDF), p.7: 'obtained Fcov(|+i) = 0.76 ± 0.01, and Fcov(|Hi) = 0.80 ± 0.01, to be compared with the theoretical value 0.83.' The abstract quotes only  
  ↳ fix: Split the record. (a) Rename the existing literal to a Theoretical record (lab 'Theoretical — odd-M phase-covariant law', uncertainty 1/3000 truncation of 5/6) so sciarri  
  ↳ **verifier:** Severity major upheld; two additions. (1) The mislabel is worse than 'the number is theoretical': the docstring attaches 0.833 to 'cloning equatorial Bloch-sphere states', and |+> IS the equatorial state -- the very datum the paper measures at 0.76, 7 sigma lo
- **U56__empirical-002** [major, conf 88, L3] `PhysProof/Validation/UltimateLaptopTest.lean:206 apple_m4_max_2025_ops_per_second (value := 15 ` · **confirmed** / novel / fix_needs_change  
  The record's own source formula does not reproduce its value: 16 × 4.5e9 × 2 = 1.44e11 ops/s, two orders of magnitude below the encoded 1.5e13 ± 0.5e13 (the interval [1e13, 2e13] e  
  ↳ evidence: Arithmetic: 16*4.5e9*2 = 1.44e11. Apple newsroom 2024-10-30 (fetched 2026-09-05): M4 Max 'up to 16-core CPU, with up to 12 performance cores and four efficiency cores', 'up to 40' GPU cores, no TFLOPS  
  ↳ fix: Make source, value and interval agree on ONE quantity: either (i) CPU ops/s from the stated formula — value := 144 * 10^9 (or 108e9 with 12 P-cores), uncertainty covering  
  ↳ **verifier:** Severity should drop from major to minor, and the fix's autonomy level with it. No theorem is false: lloyd_headline_gap_derived, apple_2025_below_lloyd_ceiling, full_trajectory_strict_ordering and apple_m4_max_consistent_with_lloyd_ceiling are all true of the 
- **U56__empirical-011** [major, conf 85, L3] `PhysProof/Validation/QuantumCloningTest.lean:318 cummins_nmr_cloning_fidelity (value := 8333/10` · **confirmed** / novel / fix_ok  
  Cummins et al. (PRL 88, 187901; arXiv quant-ph/0111098) report NO numerical experimental clone fidelity. The only '5/6' in the paper is the theoretical Bužek-Hillery marginal ('app  
  ↳ evidence: pdftotext of arXiv quant-ph/0111098 (WebFetch-saved): grep -n -E '±|%|fidelit' returns only line 101 (theory: 'state 5/6|ψ><ψ| + 1/6|ψ⊥><ψ⊥| (that is, approximate clones of |ψ> with fidelity 5/6)'), l  
  ↳ fix: Re-label the record honestly: either (i) convert it to a Theoretical record of the BH marginal as implemented (lab 'Theoretical — BH network marginal implemented in NMR;   
  ↳ **verifier:** Confirmed, and this is the sharper of the two source-fidelity defects in this unit -- unlike Sciarrino, where a real measurement was replaced by the theoretical one, here there is no experimental number in the source at all, so both the value and its uncertain

### U57__audit — 21 findings (5 major, 10 minor, 6 enhancement)

- **U57__audit-004** [major, conf 80, L3] `PhysProof/Validation/CondensedMatter/GrapheneQHETest.lean:240 graphene_rxy_nu2, :267 graphene_r` · **confirmed** / novel / fix_ok  
  Two of the four graphene benchmark nodes are theoretical constants registered as experimental measurements, so their consistency theorems have no empirical content: the `value` fie  
  ↳ evidence: (a) The file states it: `graphene_rxy_nu2` docstring carries `hygiene-ok: the value is the SI-exact R_K/2 written to its exact decimals`; same for nu10 (`the SI-exact R_K/10`). (b) The repo already pr  
  ↳ fix: L3 (statement/provenance, taxonomy): split provenance rather than deleting content. (a) Set `source`/`doi` on the two R_K-derived nodes to the SI Brochure / CODATA defini  
  ↳ **verifier:** Add to the fix: the @experiment `theory_bound_name` strings ('R_xy = R_K/2 = h/(2e^2)', 'R_K/10') must move with the source/doi swap, since they are what makes the self-check visible on the dashboard.
- **U57__audit-012** [major, conf 95, L2] `PhysProof/Validation/CondensedMatter/JosephsonTest.lean:278 josephson_cgpm_consistent_with_exac` · **confirmed** / novel / fix_needs_change  
  The theorem's name, its docstring and the module's Main-results line all say it proves the CGPM-1988 window contains the SI-2019 EXACT value 483597.848. It proves no such thing: it  
  ↳ evidence: Probe /tmp/.../agents/U57/p2.lean elaborates clean: `example : josephson_cgpm_1988.interval = Set.Icc (4835977 / 10 : R) (4835981 / 10) := by simp only [Measurement.interval, josephson_cgpm_1988]; nor  
  ↳ fix: Two options, both preserving strength. (L2) rename to `josephson_cgpm_selfband_consistent`, add the same self-band disclosure the file's pass-28 instances carry, and repo  
  ↳ **verifier:** Take option 1 only: rename to josephson_cgpm_selfband_consistent, add the file's own pass-28 tautology disclosure, repoint Main-results :116 at josephson_si_in_cgpm_window, update #check :681. Drop option 2 -- it duplicates josephson_si_in_cgpm_window. Level L
- **U57__audit-013** [major, conf 94, L2] `PhysProof/Validation/CondensedMatter/SuperconductorTest.lean:230 nb_critical_temp, :244 ybco_cr` · **confirmed** / partially / fix_ok  
  Three `dimension` tags carry stated reasons that are false, and the same physical quantity is tagged two different ways inside this one directory. `nb_critical_temp` and `ybco_crit  
  ↳ evidence: `Dimension.temperature_` is defined at PhysProof/Foundations/Units.lean:272 and used at PhysProof/Validation/CondensedMatter/CondensedMatterClassicsTest.lean:335 (helium4_lambda_temperature), :369 (de  
  ↳ fix: L1/L2, no statement changes -- the field is metadata, not used by `consistentWith`. (a) Retag `nb_critical_temp` and `ybco_critical_temp` as `Dimension.temperature_`, mat  
  ↳ **verifier:** Scope the claim: two stated reasons are false/inaccurate (nb_critical_temp, von_klitzing_1980_original); ybco_critical_temp's comment 'temperature in K' is a mismatched tag with no false reason attached. Side effect to expect: retagging nb/ybco to temperature_
- **U57__audit-014** [major, conf 85, L1] `PhysProof/Validation/CondensedMatter/SuperconductorTest.lean:208 london_penetration_al vs PhysP` · **confirmed** / novel / fix_ok  
  Two files in this directory give aluminum's London penetration depth as two disjoint numbers, both attributed to the same textbook and the same DOI. `london_penetration_al` encodes  
  ↳ evidence: SuperconductorTest.lean: `value := 50 -- 50 nm`, `uncertainty := 5`, `source := "Tinkham, Introduction to Superconductivity (2004)"`, `doi := "10.1007/b97452"`. CondensedMatterClassicsTest.lean alumin  
  ↳ fix: L1: reconcile in-source. Tinkham Table 2.2's 16 nm is the clean-limit London depth lambda_L(0); 50 nm is the measured/effective depth in real (impure, thin-film) Al. Say   
  ↳ **verifier:** Verify the Tinkham table reading before editing (the fix's premise, not its form, is the open part). The annotation must not imply the two numbers are the same quantity -- london_penetration_al_consistent's [30,70] band excludes 16, so the two must be named as
- **U57__audit-015** [major, conf 88, L1] `PhysProof/Validation/CondensedMatter/SuperconductorTest.lean:194 bcs_gap_ratio (and :260 bcs_ga` · **confirmed** / novel / fix_ok  
  The directory carries three records of the quantity both files call UNIVERSAL (2*Delta/k_B T_c), and two of them are provably disjoint: `bcs_gap_ratio` = 3.53 +- 0.02 (interval [3.  
  ↳ evidence: Probe /tmp/.../agents/U57/p3.lean elaborates clean: `example : bcs_gap_ratio.disjointFrom bcs_ratio_aluminum := Measurement.disjointFrom_of_upper_lt_lower bcs_ratio_aluminum bcs_gap_ratio (by simp [bc  
  ↳ fix: L1, ~10 LOC, strengthening only: (a) add `theorem bcs_ratio_records_in_tension : bcs_gap_ratio.disjointFrom bcs_ratio_aluminum` (verified above) with a docstring saying t  
  ↳ **verifier:** Fix (c) has two branches: the docstring note is L1 as claimed; RENAMING bcs_gap_ratio_near_universal is L2 and touches three in-file sites (:260 decl, :283 use inside bcs_gap_ratio_matches_derived, :452 #check).

### U57__empirical — 17 findings (7 major, 10 minor)

- **U57__empirical-001** [major, conf 88, L3] `PhysProof/Validation/CondensedMatter/CasimirQHETest.lean:178-190 (casimir_force_decca), :131-13` · **confirmed** / novel / fix_ok  
  The record `casimir_force_decca` encodes 1.000 ± 0.005 (0.5%) 'at separations 160-750 nm' and cites PRL 91, 050402 (2003), but that paper reports agreement 'better than 1% in the 0  
  ↳ evidence: WebFetch https://arxiv.org/abs/quant-ph/0306136 (= PRL 91 050402): title 'Measurement of the Casimir force between dissimilar metals'; abstract: 'Measurements were performed for separations in the 0.2  
  ↳ fix: Either (a) re-cite the record to the paper that actually reports ≤0.5% agreement at 160-750 nm (Decca et al., Ann. Phys. 318, 37 (2005), quant-ph/0503105, or Decca et al.  
  ↳ **verifier:** One correction to the finding's own reasoning: under fix (b) `casimir_matches_qft` would NOT fail. `Measurement.consistentWith` is non-strict containment (Consistency.lean:113/:143), so an honest 1.00 +/- 0.01 sits ON the [0.99,1.01] band edges and the theorem
- **U57__empirical-002** [major, conf 85, L3] `PhysProof/Validation/CondensedMatter/CasimirQHETest.lean:194-207 (qhe_resistance), :285-297 (QH` · **confirmed** / novel / fix_ok  
  `qhe_resistance` is a Measurement with value := 1 and uncertainty := 0, cited to von Klitzing 1980 (DOI) but dated 2019 and labelled 'NIST standard'. No experiment reports a ratio   
  ↳ evidence: File lines 203-205: `year := 2019 -- NIST current standard`, `value := 1`, `uncertainty := 0 -- < 10⁻⁹ relative, effectively exact at our precision`; doi := 10.1103/PhysRevLett.45.494 (1980 discovery   
  ↳ fix: Replace with a real universality datum: e.g. Ribeiro-Palau et al., Nature Nanotech. 10, 965 (2015), graphene-vs-GaAs R_K agreement (1 ± 8.2e-11 relative) or Schopfer & Po  
  ↳ **verifier:** Trim one over-claim: 'Post-2019 R_K is SI-exact by definition, so a ratio to h/(nu e^2) = 1 is a tautology' is too strong. Post-2019 R_K is exact as a NUMBER, but 'the Hall resistance of a real device equals h/(nu e^2)' remains a physical claim, and it is exac
- **U57__empirical-006** [major, conf 80, L3] `PhysProof/Validation/CondensedMatter/CondensedMatterClassicsTest.lean:371-386 (bkt_universal_ju` · **confirmed** / novel / fix_ok  
  `bkt_universal_jump_temperature = 1.18 ± 0.05 K` is presented as a Measurement 'Bishop & Reppy, PRL 40, 1727 (1978)' with a DOI and `lab:` field, but the file itself admits (lines   
  ↳ evidence: Lines 191-193: 'For an ⁴He film of typical areal density ~ 0.4 atoms / Å², the BKT transition occurs near T_BKT ≈ 1.18 K (within the [1.0, 1.5] K window of Bishop & Reppy's experimental ensemble)'. Li  
  ↳ fix: Replace the Measurement by the quantity Bishop-Reppy actually measured: the dimensionless ratio [ρ_s(T_c⁻)/T_c] / [8πk_B(m/h)²] = 1.0 ± 0.1 (or their reported K_R value)   
  ↳ **verifier:** Evidence the finder did not use, and it is the strongest in the file: `bkt_sigma_jump_prediction_corollary` (:759-790) builds a physical prediction on this window and describes it as 'the genuine +/-4.2 % temperature measurement' whose width 'is driven entirel
- **U57__empirical-007** [major, conf 85, L3] `PhysProof/Validation/CondensedMatter/FQHEFractionalChargeTest.lean:247-259 (laughlin_1983_fqhe_` · **partially** / novel / fix_ok  
  `laughlin_1983_fqhe_fractional_charge_third` is a Measurement record whose 'value' is the theoretical constant 1/3, truncated to 0.333 with an invented 'truncation uncertainty' ±0.  
  ↳ evidence: Lines 251-259 (value 333/1000, uncertainty 1/1000, doi Laughlin PRL 50 1395); line 77 `lab: "Theoretical (Laughlin wavefunction quasiparticle construction)"`; line 343 `theoreticalBound := Set.Icc (33  
  ↳ fix: Demote the row from Measurement to a theory constant: `def laughlinCharge : ℚ := 1/3` (or reuse `laughlin_third_quasiparticle_charge`), and make the de Picciotto/Dolev Te  
  ↳ **verifier:** Severity should drop major -> minor, and the claim should be restated without the disguise framing. What survives: (i) a theory constant occupies a `Measurement` slot and contributes a `pass: true` row to a published benchmark; (ii) its theoreticalBound is pro
- **U57__empirical-009** [major, conf 88, L3] `PhysProof/Validation/CondensedMatter/GrapheneQHETest.lean:234-275 (graphene_rxy_nu2, graphene_r` · **confirmed** / partially / fix_ok  
  The three graphene plateau 'measurements' (12906.403725 ± 0.001 Ω, 4302.13 ± 0.01 Ω, 2581.280745 ± 0.001 Ω) are attributed to Novoselov et al. 2005 / Zhang et al. 2005 with relativ  
  ↳ evidence: Lines 245-246: `value := 12906403725 / 1000000 -- (= R_K / 2)`, `uncertainty := 1 / 1000 -- ± 0.001 (dominated by R_K definitional precision)` — an uncertainty attributed to a DEFINITION, not to Novos  
  ↳ fix: Re-source the ν = 2 row to a genuine metrological graphene datum (Ribeiro-Palau et al., Nat. Nanotechnol. 10, 965 (2015): R_H(ν=2) agrees with R_K/2 to (−0.9 ± 8.2)×10⁻¹¹  
  ↳ **verifier:** One refinement the fix should carry: nu=6 is NOT an exact R_K descendant (R_K/6 = 4302.134575 vs the stored 4302.13, a 6-digit truncation, as `graphene_plateaus_pin_RK`'s third conjunct records as a band rather than an equality), so re-sourcing or relabelling 
- **U57__empirical-010** [major, conf 85, L3] `PhysProof/Validation/CondensedMatter/GrapheneQHETest.lean:277-288 (graphene_berry_phase), :415-` · **confirmed** / partially / fix_needs_change  
  `graphene_berry_phase = 3.14159 ± 0.001 rad` is presented as a Shubnikov–de Haas phase-shift MEASUREMENT (Zhang 2005 / Novoselov 2005) with '± 0.001 (Shubnikov-de Haas phase resolu  
  ↳ evidence: Lines 285-286 `value := 314159 / 100000 -- 3.14159 rad (≈ π)`, `uncertainty := 1 / 1000 -- ± 0.001 (Shubnikov-de Haas phase resolution)`. WebFetch arxiv.org/abs/cond-mat/0509355 abstract: 'The relevan  
  ↳ fix: Encode the quantity actually measured: the SdH phase offset β = 0.5 ± 0.05 (dimensionless, units of 2π) or Berry phase = π(1 ± 0.1) rad with the fit uncertainty from Zhan  
  ↳ **verifier:** FIX NEEDS ONE CHANGE: 'Retire `graphene_berry_phase_literal_encloses_pi`' over-corrects. The theorem is true, honest, self-scoped, and functions as the node's drift lock ('fatal to value drift'); under the finding's own preferred restatement (pi(1 +/- 0.1) rad
- **U57__empirical-011** [major, conf 95, L3] `PhysProof/Validation/CondensedMatter/SuperconductorTest.lean:190-202 (bcs_gap_ratio), :156-160 ` · **confirmed** / partially / fix_ok  
  `bcs_gap_ratio = 3.53 ± 0.02` is presented as a MEASURED 'universal' BCS gap ratio 'for conventional superconductors' citing 'Townsend & Sutton, Proc. R. Soc. A 264, 119 (1961)', D  
  ↳ evidence: WebFetch https://api.crossref.org/works/10.1098/rspa.1961.0189 → title 'On the zeros of the derivative of a polynomial', author Kurt Mahler, Proc. R. Soc. A 264, 145-154 (1961). Lean probe (scratchpad  
  ↳ fix: Replace the record with a real material datum and its real source (e.g. Townsend & Sutton, Phys. Rev. 128, 591 (1962), DOI 10.1103/PhysRev.128.591: Sn 2Δ/k_BT_c = 3.46 ±   
  ↳ **verifier:** One framing trim: 'the project encodes two incompatible measurements of the same observable class' is stronger than the evidence. The two rows name different subjects -- a claimed UNIVERSAL value for conventional superconductors vs an aluminum-specific value -

### U58__audit — 14 findings (4 major, 6 minor, 4 enhancement)

- **U58__audit-002** [major, conf 99, L1] `PhysProof/Validation/CosmologyGravity/CMBTest.lean:185 hubble_shoes (docstring)` · **confirmed** / partially / fix_ok  
  The `hubble_shoes` docstring asserts 'The Hubble tension: 5σ discrepancy with Planck.' The same file's kernel-checked `hubble_tension_ge_four_sigma` (line 266) proves the OPPOSITE   
  ↳ evidence: grep -n '5σ' PhysProof/Validation/CosmologyGravity/CMBTest.lean -> 185 (`The Hubble tension: 5σ discrepancy with Planck.`), 260/263/264 (the refuting note). Recomputation: Δ = 73.04-67.36 = 5.68, Δ² =  
  ↳ fix: L1 docstring edit: change line 185 to 'The Hubble tension: ~4.85σ discrepancy with Planck on the encoded literals (see `hubble_tension_ge_four_sigma`); Riess et al. 2022   
  ↳ **verifier:** minor / docstring imprecision. CMBTest.lean:185's bare '5-sigma discrepancy' is not qualified, while the file's own hubble_tension_ge_four_sigma (line 266) proves 4.8 <= Delta/sigma_c < 4.9 on the encoded literals and its docstring already states the 5-sigma c
- **U58__audit-007** [major, conf 84, L2] `PhysProof/Validation/CosmologyGravity/GravitationalWaveTest.lean:305 ligo_bbh_count (+ @experim` · **confirmed** / novel / fix_needs_change  
  `ligo_bbh_count` encodes 90 and is labelled a BINARY BLACK HOLE count at four sites (declaration name `ligo_bbh_count`; `experimentName := "LIGO/Virgo BBH merger count (O1-O3)"`; d  
  ↳ evidence: sed -n '298,310p' GravitationalWaveTest.lean: `def ligo_bbh_count ... experimentName := "LIGO/Virgo BBH merger count (O1-O3)" ... value := 90; uncertainty := 5`. The file's own REFERENCES entry quotes  
  ↳ fix: L2 (public rename): rename to `ligo_cbc_count`, set `experimentName := "LIGO/Virgo compact-binary-coalescence count (O1-O3)"`, and fix the docstring/NARRATIVE/@experiment  
  ↳ **verifier:** major / mislabelled datum. ligo_bbh_count (GravitationalWaveTest.lean:305) encodes GWTC-3's cumulative 90 COMPACT-BINARY-COALESCENCE count as a BINARY BLACK HOLE count at FIVE sites (:302 docstring, :306 experimentName, :91 @experiment row, :172 NARRATIVE, :19
- **U58__audit-010** [major, conf 97, L1] `PhysProof/Validation/CosmologyGravity/PrecisionGRTest.lean:247 gw_speed_ratio + :294 TestablePr` · **confirmed** / partially / fix_needs_change  
  The GW170817 speed-of-gravity datum is transcribed TWICE in this directory -- `speed_of_gravity` (GravitationalWaveTest.lean) and `gw_speed_ratio` (PrecisionGRTest.lean) -- with by  
  ↳ evidence: grep -n 'uncertainty := 3' both files: GravitationalWaveTest.lean:296 `uncertainty := 3 / 10 ^ 15`; PrecisionGRTest.lean:254 `uncertainty := 3 / 1000000000000000`. Bands: GravitationalWaveTest.lean:40  
  ↳ fix: L1 for the band (ratchet-legal tightening, never widening): retarget `GWSpeedTest.theoreticalBound` to the s889 band `Set.Icc (1 - 1e-14) (1 + 1e-14)`; `gwSpeedTest_consi  
  ↳ **verifier:** major, split in two. (i) L1, ratchet-legal: retarget GWSpeedTest.theoreticalBound (PrecisionGRTest.lean:298) to the s889 band [1-1e-14, 1+1e-14]; kernel-verified to close by the existing proof. The repo's own .empirical-slack-report.json already grades the cur
- **U58__audit-011** [major, conf 96, L1] `PhysProof/Validation/CosmologyGravity/ (all 10 files; purity claims at BlackHoleShadowTest.lean` · **confirmed** / novel / fix_ok  
  Four files in this unit assert purity in prose -- 'Zero sorrys, zero axioms' (BlackHoleShadowTest NARRATIVE) and 'No sorrys, no axiom dependencies beyond the kernel' (three diffRat  
  ↳ evidence: `grep -rn 'assert_no_sorry\|assert_pure_kernel' PhysProof/Validation/CosmologyGravity/` returns nothing. `grep -rln assert_no_sorry PhysProof/Validation/` returns 18 files (e.g. GravEntanglementTest.l  
  ↳ fix: L1: hand-add an `assert_no_sorry <name>` block at the end of each file for its headline declarations (the *_consistent theorems, the *_long_chain_* theorems, the *_matche  
  ↳ **verifier:** minor / unguarded purity claim. Four files in the unit assert purity in prose and no declaration in the 10-file, 5283-line subdirectory carries a guard (18 sibling Validation files do). The claim is TRUE today (census + my own #print axioms on six headline the

### U58__empirical — 17 findings (1 major, 9 minor, 7 enhancement)

- **U58__empirical-002** [major, conf 75, L3] `PhysProof/Validation/CosmologyGravity/BBNDeuteriumTest.lean:393-404 (instance TestablePredictio` · **confirmed** / novel / fix_ok  
  A published 2022 determination of the SAME observable (primordial Yp) lands OUTSIDE the encoded helium theory band [0.24, 0.26]: EMPRESS VIII (Matsumoto et al. 2022, ApJ 941, 167;   
  ↳ evidence: WebFetch https://arxiv.org/abs/2203.09617 abstract: 'we obtain Y_P = 0.2370^{+0.0034}_{-0.0033}'. Recompute: 0.2370-0.0033 = 0.2337 < 0.24 (band lower edge); 0.2370+0.0034 = 0.2404 < 0.24709-0.00017 =  
  ↳ fix: Add `bbn_helium4_observed_empress2022 : Measurement` (0.2370 +- 0.0034, symmetric superset) with an honest-negation theorem `¬ bbn_helium4_observed_empress2022.consistent  
  ↳ **verifier:** Downgrade severity major -> minor. Claim, corrected: the file presents helium-4 as concordant on a single dataset (Aver 2021) while a 2022 precision determination of the same observable, EMPRESS VIII (Matsumoto et al., ApJ 941, 167; arXiv:2203.09617; Y_P = 0.2

### U59__audit — 25 findings (2 critical, 10 major, 9 minor, 4 enhancement)

- **U59__audit-002** [critical, conf 92, L3] `PhysProof/Validation/ParticlePhysics/BellTest.lean:255-267 (def giustina2015) and 269-281 (def ` · **confirmed** / novel / fix_needs_change  
  The Giustina 2015 and Shalm 2015 Measurement records assert CHSH S-values (2.36 +- 0.10 and 2.37 +- 0.09) that appear NOWHERE in the papers they cite. Both experiments used a CH-Eb  
  ↳ evidence: arXiv:1511.03190 (Giustina et al., PRL 115, 250401) downloaded to scratchpad/agents/U59/1511.03190.txt: `grep -n '2\.36\|CHSH'` returns NOTHING; the paper states 'We employed a CH-Eberhard (CH-E) type  
  ↳ fix: Two honest options, neither weakening any statement. (a) Preferred: replace the two records' payloads with the quantities the papers actually report -- e.g. a `giustina20  
  ↳ **verifier:** Severity: MAJOR, not critical - no kernel statement is false or vacuous; all downstream theorems are true of the encoded literals, and the defect is a false ATTRIBUTION in docstrings + REFERENCES + @experiment metadata. Caveat inherited from the finder and not
- **U59__audit-003** [critical, conf 92, L3] `PhysProof/Validation/ParticlePhysics/CHSHLoopholeFreeTest.lean:176-198 (def shalm_chsh, def giu` · **confirmed** / novel / fix_needs_change  
  The same two unsourced CHSH S-values as U59__audit-002 are mirrored here as `shalm_chsh` (2.37 +- 0.09) and `giustina_chsh` (2.36 +- 0.10), and are then load-bearing for FOUR downs  
  ↳ evidence: Same primary sources as U59__audit-002 (scratchpad/agents/U59/1511.03190.txt, 1511.03189.txt): zero occurrences of '2.36', '2.37', or 'CHSH'; Giustina reports J = 7.27e-6 against a CH-Eberhard bound J  
  ↳ fix: Fix in lockstep with U59__audit-002 (the two files are pinned by `chsh_cross_file_measurement_coherence`, so a one-sided edit fails the build — which is the lock working   
  ↳ **verifier:** Same severity correction as -002 (major, not critical: the theorems are true of the literals; the attribution is what is wrong). The finder is right that the lock forces the two files to move together - that is the lock working. Same fix re-ordering as -002: p
- **U59__audit-001** [major, conf 95, L1] `PhysProof/Validation/ParticlePhysics/BellTest.lean:245-253 (def aspect1982); REFERENCES block l` · **confirmed** / novel / fix_ok  
  The `aspect1982` Measurement is a citation chimera: it carries the TITLE of Aspect-Grangier-Roger PRL 49, 91 (1982), the AUTHORS of Aspect-Dalibard-Roger, the page/DOI of PRL 49, 1  
  ↳ evidence: crossref 10.1103/PhysRevLett.49.1804 -> 'Experimental Test of Bell's Inequalities Using Time-Varying Analyzers', Aspect/Dalibard/Roger, PRL 49, 1804-1807 (1982). crossref 10.1103/PhysRevLett.49.91 ->   
  ↳ fix: Re-point the record at its actual source: source := 'Aspect, Grangier & Roger, Phys. Rev. Lett. 49, 91 (1982)', doi := '10.1103/PhysRevLett.49.91'; correct the REFERENCES  
  ↳ **verifier:** Fix is right and preserves every statement (2.682 > 2 and 2.712^2 = 7.3549 <= 8 both recomputed). Autonomy caveat: the metadata correction (source/doi/REFERENCES/@experiment) is L1, but the OPTIONAL value change 270/100 -> 2697/1000 is not - it moves a datum t
- **U59__audit-005** [major, conf 90, L1] `PhysProof/Validation/ParticlePhysics/AsymptoticFreedomTest.lean:240-250 (def alpha_s_1tev); REF` · **confirmed** / novel / fix_ok  
  `alpha_s_1tev` = 0.0876 +- 0.0047 is attributed to 'CMS, Eur. Phys. J. C 75, 186 (2015)', doi 10.1140/epjc/s10052-015-3376-y. That DOI/page is CMS's 3-JET paper, which reports no s  
  ↳ evidence: crossref 10.1140/epjc/s10052-015-3376-y -> 'Measurement of the inclusive 3-jet production differential cross section in proton-proton collisions ... and determination of the strong coupling constant i  
  ↳ fix: Set source := 'CMS Collaboration, Eur. Phys. J. C 75, 288 (2015)', doi := '10.1140/epjc/s10052-015-3499-1'; fix the REFERENCES entry's page (288, not 186) and DOI, and th  
  ↳ **verifier:** Fix correct and L1. IMPORTANT cross-unit correction: U59__empirical-003 reports the same defect but labels arXiv:1410.6765 as 'EPJC 75, 186' - that is wrong; 1410.6765 is article 288. THIS unit has the mapping right, so if the two findings are merged, keep thi
- **U59__audit-009** [major, conf 93, L1] `PhysProof/Validation/ParticlePhysics/ConstructiveQFTTest.lean REFERENCES block, the Migdal entr` · **confirmed** / novel / fix_ok  
  'Migdal, "Recursion Equations in Gauge Field Theories", Phys. Lett. B 69, 421 (1975)' with doi 10.1016/0370-2693(75)90587-6 names a paper that does not exist at that locator: the D  
  ↳ evidence: `curl -sI https://doi.org/10.1016/0370-2693(75)90587-6` -> HTTP/2 404 (doi.org itself, not just crossref). crossref journal query for ISSN 0370-2693 restricted to 1977 returns volumes 66, 68, 70 -- i.  
  ↳ fix: Replace the entry with the real locator: A. A. Migdal, 'Recursion equations in gauge field theories', Zh. Eksp. Teor. Fiz. 69, 810 (1975) [Sov. Phys. JETP 42, 413 (1975)]  
  ↳ **verifier:** Fix correct, L1. Severity 'major' is justified not because the reference was invented but because the non-resolving DOI and impossible volume/year reach a PUBLISHED surface: the same garbled locator sits in the @experiment YAML at ConstructiveQFTTest.lean:39 a
- **U59__audit-010** [major, conf 88, L2] `PhysProof/Validation/ParticlePhysics/ConstructiveQFTTest.lean:355-406 (bakryEmeryCurvature_SUN,` · **confirmed** / novel / fix_ok  
  Five declarations are duplicated verbatim between these two files (root namespace here, `PhysProof.*` there), and the session-647 HONESTY NOTE that was attached to the SpecialOrtho  
  ↳ evidence: `grep -rn 'bakryEmeryCurvature_SUN\|killingFormCoefficient_SUN' PhysProof/ | grep -v ConstructiveQFTTest` returns SpecialOrthogonalGroup.lean:2203 `def bakryEmeryCurvature_SUN (N : N) : R := N / 4`, :  
  ↳ fix: L2. Delete the local copies from ConstructiveQFTTest.lean, import PhysProof.Algebra.LieGroup.SpecialOrthogonalGroup, and reference `PhysProof.bakryEmeryCurvature_SUN` / `  
  ↳ **verifier:** ENRICHMENT: a THIRD honest copy of the neighbouring constant exists that the finder did not see - PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean:1182 `def fourthHaarMoment_SUN (_N : N) : R := 2  -- literature value, exact for all N >= 2`, with a full 'not a 
- **U59__audit-011** [major, conf 90, L3] `PhysProof/Validation/ParticlePhysics/ConstructiveQFTTest.lean:408-440 (def fourthHaarMoment_SUN` · **confirmed** / novel / fix_ok  
  `def fourthHaarMoment_SUN (_N : N) : N := 2` discards its argument and returns the constant 2. Its name and docstring assert a Haar-measure fact -- mu_4 = E[|chi|^4]/(E[|chi|^2])^2  
  ↳ evidence: Source at line 429: `def fourthHaarMoment_SUN (_N : N) : N := 2`; the underscore parameter name is the direct evidence that N is unused. Lines 435-437 are `:= rfl`. Line 425 carries the U(1) claim. Co  
  ↳ fix: Three parts, none weakening anything. (1) Delete the false sentence about N = 1, or state the truth: mu_4 = 1 for N = 1 and mu_4 = 2 for N >= 2 -- which then makes `fourt  
  ↳ **verifier:** ENRICHMENT that makes the fix cheaper and better than the one proposed: the honest sibling ALREADY EXISTS in-tree at PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean:1182 - `def fourthHaarMoment_SUN (_N : N) : R := 2  -- literature value, exact for all N >= 2`
- **U59__audit-014** [major, conf 94, L1] `PhysProof/Validation/ParticlePhysics/GlueballTest.lean: NARRATIVE block line 145; file-header '` · **confirmed** / novel / fix_ok  
  The s797 record correction (Morningstar & Peardon 1999 -> Chen et al. 2006, and the restoration of the dropped +-80/+-120 MeV systematics) landed on the three `def` docstrings but   
  ↳ evidence: `sed -n '143,150p'` of the NARRATIVE vs `def glueball_0pp` at line 25-33 (`source := "Chen et al., Phys. Rev. D 73, 014516 (2006)"`, `uncertainty := 94 / 1000`). `theorem glueball_2pp_0mp_overlap` at   
  ↳ fix: Docstrings only. (a)+(d) Replace 'Morningstar & Peardon 1999' with 'Chen et al. 2006' and '1.71 +- 0.05' with '1.710 +- 0.094 (stat (+) syst)' in the NARRATIVE and in `ch  
  ↳ **verifier:** Fix correct, docstring/narration only, L1, no literal or statement changes. Add two surfaces the finding does not enumerate: the @dashboard 'ref:' at line 15 ('Morningstar & Peardon (1999), Chen et al. (2006), Bali (2000)') and the '## References' list at line
- **U59__audit-016** [major, conf 93, L1] `PhysProof/Validation/ParticlePhysics/HiggsTest.lean:13-23 (def higgs_mass_combined); REFERENCES` · **confirmed** / novel / fix_ok  
  `higgs_mass_combined` = 125.25 +- 0.17 GeV is attributed to 'ATLAS & CMS Collaborations, Nature 607, 52-59 (2022)', doi 10.1038/s41586-022-04893-w. Two errors: (a) that paper is by  
  ↳ evidence: arXiv:2207.00092 (the accepted version, downloaded to scratchpad/agents/U59/atlas.txt; its own header line 4-5 reads 'Nature 607, 52-59 (2022) / DOI: 10.1038/s41586-022-04893-w'): line 13 gives the au  
  ↳ fix: Re-point the record at the source of the number. If 125.25 +- 0.17 is wanted, cite PDG (Workman et al., PTEP 2022 083C01, doi 10.1093/ptep/ptac097) as `source`/`doi`, mat  
  ↳ **verifier:** Fix correct. Autonomy: L1 for the REFERENCES/@dashboard/@experiment metadata and the author string, but re-pointing `source`/`doi` on the def and (if chosen) changing the value is L2 because the @experiment YAML publishes into data/experiment-benchmark.json. T
- **U59__audit-019** [major, conf 94, L3] `PhysProof/Validation/ParticlePhysics/MuonGMinus2Test.lean: @dashboard `desc` (line 9) and `rele` · **confirmed** / novel / fix_ok  
  The file's published narration asserts as CURRENT a claim the field retracted sixteen months ago. `desc:` reads 'Muon anomalous magnetic moment -- 5 sigma tension between Fermilab   
  ↳ evidence: arXiv:2505.21476 abstract (fetched via the arXiv API): 'The most important development since WP20 is the change in the estimate of the leading-order hadronic-vacuum-polarization (LO HVP) contribution   
  ↳ fix: Nothing existing is weakened or deleted -- the WP20 theorems stay, correctly labelled as the WP20-relative historical tension. Add (a) `def muon_amu_sm_wp25 : Measurement  
  ↳ **verifier:** Fix is correct, well-scoped and the highest-value item in the unit: it adds rather than deletes, keeps every WP20 theorem correctly relabelled as the historical WP20-relative tension, and exercises the Falsifiability machinery in the direction it was built for
- **U59__audit-021** [major, conf 92, L2] `PhysProof/Validation/ParticlePhysics/QCDTest.lean:123-128 (theorem su3_gauge_dimension_kernel_c` · **confirmed** / novel / fix_ok  
  `su3_gauge_dimension_kernel_check : su3_gauge_dimension.value = (Fintype.card (Fin 8) : Q)` is `8 = 8`. Its name says 'kernel_check' and its docstring says the PDG-cited dimension   
  ↳ evidence: QCDTest.lean's four imports are TestablePrediction, ParticleZooTest, ParticlePhysics.AsymptoticFreedomTest, Mathlib.Util.AssertNoSorry -- none reaches `gellMann`. `grep -rn 'def gellMann\b\|def gellMa  
  ↳ fix: Strengthen the statement rather than weaken the claim, ~10 LOC. Add `import PhysProof.Geometry.FiberBundle.Curvature` (Validation -> Geometry is already precedented in th  
  ↳ **verifier:** Fix is correct and feasible - I verified the ingredients. Namespace correction the applier will need: the lemmas are `PhysProof.GaugeLieAlgebra.gellMannMatrix_linearIndependent` and `PhysProof.GaugeLieAlgebra.gellMannMatrix_bracket_eq` (not `PhysProof.*`), bot
- **U59__audit-022** [major, conf 90, L3] `PhysProof/Validation/ParticlePhysics/QuarkMassTest.lean:70-81 (def charm_quark_mass); the file'` · **confirmed** / novel / fix_ok  
  `charm_quark_mass.uncertainty` is encoded as 4/1000 while the file itself records that PDG 2024 publishes 1.2730 +- 0.0046 GeV. The stored sigma is 13% NARROWER than the published   
  ↳ evidence: The file's own pass-28 provenance block, lines 27-28: 'm_c 1.2730 +- 0.0046 (2022: 1.27 +- 0.02; the file's sigma_c = 0.004 rounds 0.0046 - see `charm_bottom_quark_disjoint`)'. The def at line 79 read  
  ↳ fix: Set `uncertainty := 46 / 10000` (and optionally `value := 12730 / 10000` for symmetry with the published digits), then re-run the two consumers. `charm_bottom_quark_disjo  
  ↳ **verifier:** Two corrections to the finding, neither fatal. (1) The value literal is NOT a truncation: 1273/1000 = 1.273 is the correct rounding of both 1.2730 (PDG 2024) and 1.2729 (PDG 2026), so only the uncertainty needs restoring. (2) Severity is closer to minor than m

### U59__empirical — 16 findings (7 major, 8 minor, 1 enhancement)

- **U59__empirical-001** [major, conf 92, L3] `PhysProof/Validation/ParticlePhysics/BellTest.lean:266 giustina2015 (S = 2.36 ± 0.10), :280 sha` · **confirmed** / novel / fix_needs_change  
  The two records encode CHSH S-values 'S = 2.36 ± 0.10' (Giustina 2015, PRL 115 250401) and 'S = 2.37 ± 0.09' (Shalm 2015, PRL 115 250402) and the docstrings quote them as published  
  ↳ evidence: pdftotext of arXiv:1511.03190 (Giustina): grep -n -i 'CHSH\|2\.3[0-9]\|S =' returns nothing; grep 'J-value' -> line 509 'corresponding to a J-value of 7.27 × 10−6', line 516 'p-value of 3.74 × 10−31'.  
  ↳ fix: Do not keep the numbers. Either (a) retire the four Measurement records and the YAML entries and the dependent theorems (the Hensen 2015 and Storz 2023 records are genuin  
  ↳ **verifier:** SEVERITY AND DIRECTION UPHELD (major). Two corrections to the write-up. (1) Drop option (a). Retiring the records/theorems discards recoverable empirical content and is the wrong default under the charter; option (b) -- re-encode Giustina as its published CH-E
- **U59__empirical-002** [major, conf 90, L1] `PhysProof/Validation/ParticlePhysics/BellTest.lean:252 aspect1982 (source/doi fields), REFERENC` · **confirmed** / novel / fix_ok  
  The value S = 2.70 ± 0.015 (published S_expt = 2.697 ± 0.015) is the two-channel-polarizer result of Aspect, Grangier & Roger, PRL 49, 91 (1982), DOI 10.1103/PhysRevLett.49.91. The  
  ↳ evidence: Crossref: 10.1103/PhysRevLett.49.1804 -> 'Experimental Test of Bell's Inequalities Using Time-Varying Analyzers', Aspect/Dalibard/Roger, PRL 49 1804-1807 (1982-12-20); 10.1103/PhysRevLett.49.91 -> 'Ex  
  ↳ fix: L1 metadata fix: set source := 'Aspect, Grangier & Roger, Phys. Rev. Lett. 49, 91 (1982)', doi := '10.1103/PhysRevLett.49.91', fix the REFERENCES author list, YAML doi/re  
  ↳ **verifier:** Unchanged. One addition to the fix scope: the def docstring at BellTest.lean:241-243 also opens 'Aspect et al. (Phys. Rev. Lett. 49, 1804, 1982) report S = 2.70 +- 0.015' and needs the same correction, and the CHSHLoopholeFreeTest sibling should be checked for
- **U59__empirical-003** [major, conf 95, L1] `PhysProof/Validation/ParticlePhysics/AsymptoticFreedomTest.lean:180 alpha_s_1tev (value 0.0876,` · **confirmed** / novel / fix_ok  
  CMS EPJC 75, 186 (2015) (arXiv:1410.6765) Table 5 gives, for the highest bin (pT 905-2116 GeV, Q = 1007 GeV), alpha_s(Q) = 0.0866 +0.0057 −0.0036. The record's 0.0876 ± 0.0047 is t  
  ↳ evidence: pdftotext arXiv:1410.6765, Table 5 (lines 2281-2384): '905–2116 | 1007 | 0.1176 +0.0111/−0.0065 | 0.0866 +0.0057/−0.0036'; Table 6 line ~2444: exp uncertainty for that bin '±0.0047'. grep -n '0\.0876'  
  ↳ fix: Keep the kernel interval if desired (it is a superset-preserving symmetrization) but state the provenance honestly: docstring/YAML 'published 0.0866 +0.0057/−0.0036 at Q   
  ↳ **verifier:** Confirmed at major, with one mitigating fact the finder should state and one aggravating one. Mitigating: the ENCODED interval is [829/10000, 923/10000] = [0.0829, 0.0923] (probe-verified), a faithful superset of the published [0.0830, 0.0923] -- so no consist
- **U59__empirical-007** [major, conf 93, L1] `PhysProof/Validation/ParticlePhysics/HiggsTest.lean:~112 higgs_mass_combined (experimentName 'H` · **confirmed** / novel / fix_ok  
  m_H = 125.25 ± 0.17 GeV is not an 'ATLAS+CMS combined' measurement from Nature 607, 52 (2022). That DOI is the ATLAS-only paper 'A detailed map of Higgs boson interactions by the A  
  ↳ evidence: Crossref 10.1038/s41586-022-04893-w -> title 'A detailed map of Higgs boson interactions by the ATLAS experiment ten years after the discovery', author 'The ATLAS Collaboration'; pdftotext of arXiv:22  
  ↳ fix: L1 metadata: source := 'PDG 2022, Workman et al., PTEP 2022 083C01 (Higgs boson listing, world average)', doi 10.1093/ptep/ptac097, experimentName 'Higgs boson mass (PDG   
  ↳ **verifier:** Unchanged at major. Two refinements. (1) The sharpest single artifact is HiggsTest.lean:106-110, a REFERENCES entry that attributes to 'ATLAS & CMS Collaborations' a paper Crossref lists as ATLAS-only and puts in its mouth a quotation -- 'Combined ATLAS+CMS Hi
- **U59__empirical-008** [major, conf 95, L3] `PhysProof/Validation/ParticlePhysics/MuonGMinus2Test.lean: muon_amu_sm (~line 150, 116591810(43` · **confirmed** / novel / fix_ok  
  The file's headline — a >5σ experiment-vs-SM anomaly, kernel-'derived' — is arithmetic on a superseded SM value. The Muon g-2 Theory Initiative's 2025 White Paper (arXiv:2505.21476  
  ↳ evidence: WebFetch arXiv:2505.21476 abstract: 'a_μ^SM = 116,592,033(62) × 10^-11 ... a_μ^exp − a_μ^SM = 38(63) × 10^-11, which implies that there is no tension'. WebFetch arXiv:2506.03069: 'a_μ(exp) = 116 592 0  
  ↳ fix: L3 (statement/taxonomy): add a second SM record muon_amu_sm_wp25 = 116592033(62)e-11 (arXiv:2505.21476 / Phys. Rep. 2025) and a final-experiment record 116592071.5(14.5)e  
  ↳ **verifier:** Unchanged at major. One mitigation to record so the fix does not overstate the neglect: the file is NOT wholly silent -- the `muon_gminus2_five_sigma_derived` docstring (line 219) already says 'The experiment/theory tension itself (and the 2025 lattice-HVP deb
- **U59__empirical-009** [major, conf 90, L3] `PhysProof/Validation/ParticlePhysics/LambShiftTest.lean: lamb_shift_2s_2p (~line 145, Lundeen-P` · **confirmed** / novel / fix_ok  
  (a) A newer, 3× more precise measurement exists and lies outside the encoded record: Bezginov et al., Science 365, 1007 (2019) measured the classic 2S₁/₂–2P₁/₂ Lamb shift as 1 057   
  ↳ evidence: pdftotext arXiv:2409.03787 (CODATA 2022) Table XI row A29: 'Bezginov et al. (2019) York ΔE_H 2P1/2−2S1/2 1 057 829.8(3.2)'; row A27: 'Lundeen and Pipkin (1981) ... 1 057 845.0(9.0)'. pdftotext arXiv:h  
  ↳ fix: L3: add lamb_shift_2s_2p_bezginov2019 (1057.8298 ± 0.0032 MHz, doi 10.1126/science.aau7807) and a kernel theorem that it is disjoint from the LP record (the tension state  
  ↳ **verifier:** Unchanged at major. Add one arithmetic detail that shows how thin the certified 'agreement' is: the two encoded intervals are [1057.836, 1057.854] and [1057.829, 1057.837], so `lamb_shift_consistent_with_qed` (a `not disjointFrom`) rests on a 1 kHz sliver, [10
- **U59__empirical-014** [major, conf 88, L1] `PhysProof/Validation/ParticlePhysics/QuarkMassTest.lean:~205 bottom_quark_mass (4.183 ± 0.007 G` · **partially** / novel / fix_wrong  
  PDG 2026 (quark-masses review eq. 60.24) gives m_b(m_b) = 4.196 ± 0.012 GeV; the new central 4.196 lies OUTSIDE the record's encoded 1σ interval [4.176, 4.190] (1.9σ of the 2024 re  
  ↳ evidence: pdftotext pdg.lbl.gov/2026/reviews/rpp2026-rev-quark-masses.pdf line 1009: 'mb (mb ) = (4.196 ± 0.009 ± 0.009[±0.012]) GeV , (60.24)'; line 974: 'mc (mc ) = (1.275 ± 0.004 ± 0.008[±0.009]) GeV (60.23)  
  ↳ fix: L1/L3: refresh bottom_quark_mass to PDG 2026 (4.196 ± 0.012) or add a 2026 record with a kernel lock that the two editions' intervals are disjoint (edition drift recorded  
  ↳ **verifier:** Rewrite as a MINOR, single-defect finding. Title: 'charm_quark_mass encodes an uncertainty narrower than its cited source'. Location: PhysProof/Validation/ParticlePhysics/QuarkMassTest.lean:242-248. Claim: uncertainty := 4/1000 against PDG 2024 summary-table +

### U60__audit — 15 findings (2 major, 9 minor, 4 enhancement)

- **U60__audit-001** [major, conf 88, L3] `PhysProof/Validation/ParticlePhysics/SpectralTest.lean:277 (energy_ratio_1s_2s) and :379 (wrong` · **confirmed** / novel / fix_ok  
  The file's headline structural prediction and its matching falsification chain carry no hydrogen physics in their statements. `energy_ratio_1s_2s : ((1:Q)/2)^2 = 1/4` is a bare rat  
  ↳ evidence: sed -n '265,285p;374,383p' SpectralTest.lean shows the statements. The file already has the honest general form one screen above: `energy_ratio (n1 n2 : N) ... : (-R_inf/n2^2)/(-R_inf/n1^2) = ((n1:Q)/  
  ↳ fix: Restate at full strength, preserving (not weakening) the claim. (1) `theorem energy_ratio_1s_2s (R_inf : Q) (hR : R_inf != 0) : (-R_inf/(2:Q)^2)/(-R_inf/(1:Q)^2) = 1/4 :=  
  ↳ **verifier:** Confirmed, with severity split. The `wrong_ratio_falsified` half is the major part -- a falsification chain advertised in the header that falsifies nothing physical, in a file that has already repaired this exact shape twice. The `energy_ratio_1s_2s` half is m
- **U60__audit-002** [major, conf 92, L3] `PhysProof/Validation/ParticlePhysics/SpectralTest.lean:497-508 (rydbergFrequency_matches_derive` · **confirmed** / novel / fix_ok  
  The pass-22 'matches derived' lock advertises a residual and a slack figure that are wrong by two to three orders of magnitude, in the direction that hides how non-load-bearing the  
  ↳ evidence: Exact rational recomputation: Ry_derived = (51099895069/10^11 * 10^6)/(137035999177/10^9)^2/2 = 13.605693122914 eV; eOverH_HzPerEV = 1602176634*10^14/662607015 = 2.417989242085e14; product = 328984196  
  ↳ fix: Two parts. (a) L1: correct the three figures in the docstring to residual 19298 Hz / 5.9x10^-12 relative / ~1.3x10^6 x slack. (b) L3 (statement strengthening, ratchet-leg  
  ↳ **verifier:** Confirmed exactly as stated, including all recomputed figures. Fix part (a) (docstring numbers -> 19298 Hz / 5.9e-12 relative / ~1.3e6 x slack) is correct and L1. Fix part (b) (tighten conjunct 4 to `< 2 * 10^4`) is verified to compile, but it leaves only 3.5%

### U60__empirical — 12 findings (3 major, 6 minor, 3 enhancement)

- **U60__empirical-001** [major, conf 95, L2] `PhysProof/Validation/ParticlePhysics/TopQuarkTest.lean:161-169 (`top_mass_cms`); also lines 12,` · **confirmed** / novel / fix_needs_change  
  `top_mass_cms` (172.52 ± 0.33 GeV) is labeled a CMS-only 2024 measurement citing 'Phys. Rev. Lett. 132, 252001 (2024)' / DOI 10.1103/PhysRevLett.132.252001. That DOI does not exist  
  ↳ evidence: Crossref https://api.crossref.org/works/10.1103/PhysRevLett.132.252001 -> HTTP 404; INSPIRE https://inspirehep.net/api/literature?q=doi:10.1103/PhysRevLett.132.252001 -> total 0. arXiv:2402.08713 abst  
  ↳ fix: Re-label the record as the ATLAS+CMS Run-1 combination: experimentName 'Top quark mass (ATLAS+CMS 7+8 TeV combination 2024)', source 'ATLAS and CMS Collaborations, Phys.   
  ↳ **verifier:** Fix is directionally right (relabel to the ATLAS+CMS 7+8 TeV combination, PRL 132, 261902 (2024), DOI 10.1103/PhysRevLett.132.261902; kernel literals 17252/100 and 33/100 are exactly that paper's, so top_mass_cms_atlas_consistent and the long-chain bundle are 
- **U60__empirical-002** [major, conf 95, L3] `PhysProof/Validation/ParticlePhysics/TopQuarkTest.lean:173-181 (`top_mass_atlas`); also lines 4` · **confirmed** / novel / fix_needs_change  
  `top_mass_atlas` = 172.52 ± 0.42 GeV cites 'ATLAS Collaboration, arXiv:2404.06586 (2024)'. arXiv:2404.06586 is a pure-mathematics paper (Pavlovic & Sukilovic, 'Sub-Riemannian LR ge  
  ↳ evidence: https://arxiv.org/abs/2404.06586 -> title 'Sub-Riemannian LR geodesic flows on Heisenberg groups', authors Milan Pavlovic, Tijana Sukilovic; no mass value. Lean probe: `example : top_mass_cms.value =   
  ↳ fix: Replace with a real ATLAS measurement, e.g. ATLAS 7+8 TeV combination m_t = 172.69 ± 0.48 GeV (Eur. Phys. J. C 79 (2019) 290, DOI 10.1140/epjc/s10052-019-6757-9) or the 2  
  ↳ **verifier:** Restating top_mass_cms_atlas_consistent is unavoidable (its second conjunct is about top_mass_atlas), and 'never widen the committed [172,173]' is the right ratchet call: ATLAS 172.69 +- 0.48 gives [172.21, 173.17] and 172.95 +- 0.53 gives [172.42, 173.48], bo
- **U60__empirical-005** [major, conf 90, L3] `PhysProof/Validation/ParticlePhysics/WBosonTest.lean:51-63 (@experiment `w_boson_mass_cdf`, the` · **confirmed** / partially / fix_needs_change  
  The CDF II anomaly (80.4335 ± 0.0094 GeV, ~7σ from the SM fit) is published in data/experiment-benchmark.json as PASSING the 'SM prediction' bound, while the same file kernel-prove  
  ↳ evidence: data/experiment-benchmark.json entry w_boson_mass_cdf: theory_bound '[80.2, 80.5]', theory_bound_name 'SM prediction', pass true. WBosonTest.lean:482-486 refutable witness 804335/10000. Lean probe: `w  
  ↳ fix: Tighten the CDF record's theory_bound to the file's own SM window '[80.339, 80.375]' (ratchet-legal tightening), set pass: false, and tag it as a historical anomaly / neg  
  ↳ **verifier:** Two corrections. (1) Category: w_boson_mass_cdf is NOT a negative control. The 5 current fails split, per prop-2026-08-30-003's own taxonomy, into honest physics misses (co_vibrational_spacing_ratio, bbn_lithium7_observed, hogan_holographic_noise_prediction) a

### U61__audit — 43 findings (3 critical, 11 major, 23 minor, 6 enhancement)

- **U61__audit-025** [critical, conf 92, L3] `PhysProof/Validation/QuantumGravity/MyrheimMeyerTest.lean:481 mmRatio (and every value derived ` · **confirmed** / novel / fix_ok  
  The file defines `mmRatio d = d!*(d-2)! / (4*(2d-2)!)` and calls it 'the Meyer (1988) Myrheim-Meyer chain-abundance dimension estimator ... f(d) = <C_2>/<C_1>^2'. That is not the M  
  ↳ evidence: THREE independent checks, all reproducible. (1) MONTE CARLO (script rerunnable; uniform sprinkling into a causal diamond, ordering fraction P, f = P/2): d=2 gives P=0.4976, f=0.2488 (matches the file'  
  ↳ fix: L3. Replace `mmRatio` with the correct closed form. Over Q, f(d) for even d is rational: f(d) = d! * (d/2 - 1)! / (4 * (3d/2 - 1)!) -- e.g. f(2)=1/4, f(4)=24*1/(4*120)=1/
- **U61__audit-028** [critical, conf 95, L3] `PhysProof/Validation/QuantumGravity/MyrheimMeyerHighDimTest.lean:233 mm_ratio_dim5, :246 mm_rat` · **confirmed** / novel / fix_ok  
  All three high-dimensional benchmark values published by this file are wrong, by factors of 4.8, 7.5 and 11.7. The file evaluates MyrheimMeyerTest.lean's `mmRatio d = d!*(d-2)!/(4*  
  ↳ evidence: (1) THE CITED SOURCE REFUTES THE FORMULA. Reid, Phys. Rev. D 67, 024034 -- named as `source` on mm_ratio_dim7 (line 264) and in the REFERENCES block (line 197) -- states verbatim (ar5iv HTML of arXiv:  
  ↳ fix: L3, blocked behind and moving with the U61__audit-025 fix to `mmRatio`. Re-key mm_ratio_dim5.value to 64/3003, dim6 to 1/112, dim7 to 512/138567; re-key the three theoret
- **U61__audit-029** [critical, conf 93, L3] `PhysProof/Validation/QuantumGravity/MyrheimMeyerHighDimTest.lean:696-703 (mm_window_excludes_ne` · **confirmed** / novel / fix_ok  
  The two-estimator reconciliation that keeps the wrong closed form alive is itself false, and it is stated in the imperative voice of a settled convention. The prose asserts that th  
  ↳ evidence: Reid 2003 (arXiv:gr-qc/0207103, ar5iv HTML), the paper this file cites, writes `f(d) = <S_2>/<N>^2 = Gamma(d+1)Gamma(d/2)/(4 Gamma(3d/2))` -- the SAME left-hand side (<2-chains>/<N>^2) that MyrheimMey  
  ↳ fix: L3, same commit as U61__audit-025/-028. Delete the convention-split prose in all three places (MyrheimMeyerTest.lean:468-479 section note and :495-503 mmRatio_three docst  
  ↳ **verifier:** Add one site the finding missed: Foundations/Pregeometry/Sprinkling.lean:248-252 carries the same claim in the imperative voice ('The chain-abundance estimator d!(d-2)!/(4(2d-2)!) of Validation/QuantumGravity/MyrheimMeyerTest.lean (mmRatio) is a DIFFERENT esti
- **U61__audit-005** [major, conf 88, L3] `PhysProof/Validation/QuantumGravity/BenincasaDowkerTest.lean:216 bd_2d_coeff_c2 (and :51-64 @ex` · **confirmed** / novel / fix_needs_change  
  The benchmark entry publishes C_2 = 8 for the 2-D Benincasa-Dowker coefficient, sourced to 'Benincasa & Dowker, Phys. Rev. Lett. 104, 181301 (2010), Table I' with DOI 10.1103/PhysR  
  ↳ evidence: arXiv:1001.2725v2 (pdftotext, saved at /tmp/claude-1000/-home-mischa-projects-PhysProof/acb3d66c-5778-40c3-8a24-b89d8a33e7d2/scratchpad/agents/U61/bd2010.txt line 369): '1/hbar S^(2)[C] = N - 2N_1 + 4  
  ↳ fix: L3 (statement/data change): correct `bdCoefficient2d 2` from 8 to 4 in PhysProof/Foundations/Pregeometry/BenincasaDowkerAction.lean:161 and correspondingly `bd_2d_coeff_c  
  ↳ **verifier:** The fix is right about C_2 (8 -> 4) but INCOMPLETE on two counts. (i) C_0 = 2 is also unjustified: it is alpha_2 + beta_2*C_1 = -2 + 4, i.e. the N-term and the layer-0 term ADDED into one coefficient, which is only valid when N = N_1 (elements = links). The fi
- **U61__audit-006** [major, conf 93, L1] `PhysProof/Validation/QuantumGravity/BenincasaDowkerTest.lean:8 (@dashboard relevance), :34,:47,` · **confirmed** / novel / fix_ok  
  Every coefficient node cites 'Benincasa & Dowker, Phys. Rev. Lett. 104, 181301 (2010), Table I' as the source of C_0 = 2, C_1 = -8, C_2 = 8. The cited paper contains NO Table I — i  
  ↳ evidence: pdftotext of arXiv:1001.2725v2 -> /tmp/claude-1000/-home-mischa-projects-PhysProof/acb3d66c-5778-40c3-8a24-b89d8a33e7d2/scratchpad/agents/U61/bd2010.txt (468 lines, full text). `grep -n 'TABLE\|Table'  
  ↳ fix: Replace every 'Table I' locator with 'eq. (13)' (the 2-d action) / 'eq. (2)' (the 4-d d'Alembertian), in this file and in BenincasaDowkerAction.lean:156. Docstring/metada  
  ↳ **verifier:** One correction to the fix's locator mapping: the 4-d action is eq. (14) (`1/hbar S^(4)[C] = N - N_1 + 9N_2 - 16N_3 + 8N_4`), not 'eq. (2)'. Use eq. (13) for 2-d and eq. (14) for 4-d.
- **U61__audit-007** [major, conf 86, L1] `PhysProof/Validation/QuantumGravity/BenincasaDowkerTest.lean:141 (NARRATIVE) and :65-77 (@exper` · **confirmed** / novel / fix_ok  
  The NARRATIVE asserts the file 'certifies that PhysProof's formal Benincasa-Dowker action ... carries the same numeric content as the original Benincasa & Dowker (2010) paper', and  
  ↳ evidence: bd2010.txt line 369 (eq. 13) and lines 377-380 defining 'N is the number of elements in C and N_i is the number of (i+1)-element inclusive order intervals'. For the 2-chain {x < y}: inclusive 2-elemen  
  ↳ fix: Rewrite the NARRATIVE and the @experiment reference to say the 6 is the value of PhysProof's OWN reflexive/binomial-subset formalisation of the BD action and is NOT the p
- **U61__audit-008** [major, conf 90, L3] `PhysProof/Validation/QuantumGravity/BoussoBoundTest.lean:255 smbh_entropy_dominance_fraction (a` · **confirmed** / novel / fix_ok  
  The benchmark publishes the SMBH share of observable-universe entropy as 0.993 +- 0.005, sourced to 'Egan & Lineweaver, ApJ 710, 1825 (2010) table 1'. Table 1 of that paper gives S  
  ↳ evidence: pdftotext -layout of arXiv:0909.3983v3 -> /tmp/claude-1000/-home-mischa-projects-PhysProof/acb3d66c-5778-40c3-8a24-b89d8a33e7d2/scratchpad/agents/U61/el2010.txt, TABLE 1 (lines 236-258): 'SMBHs  8.4+8  
  ↳ fix: L3 statement/data change: either correct the value to the Table-1-derived share (e.g. value := 1 - 2/10^7 with an uncertainty covering the tabulated error bars, or restat  
  ↳ **verifier:** Worth recording alongside: the tentative Massive-Halo-BH row (1e106) is EXCLUDED from Table 1's Total, so the ~1 reading is the correct one; if a reader ever included it the share would fall to ~3%, which is a second reason the 0.993 literal has no provenance.
- **U61__audit-012** [major, conf 95, L1] `PhysProof/Validation/QuantumGravity/GravEntanglementTest.lean:9 (@dashboard desc)` · **confirmed** / novel / fix_ok  
  The @dashboard `desc` attributes the 2025 Nature paper to 'Doener-Grossardt': 'A 2025 Nature result (Doener-Grossardt / "Classical theories of gravity produce entanglement", Nature  
  ↳ evidence: https://api.crossref.org/works/10.1038/s41586-025-09595-7 -> Title: 'Classical theories of gravity produce entanglement'; Authors: Joseph Aziz and Richard Howl; Journal: Nature; Year: 2025. `grep -n '  
  ↳ fix: Replace 'Doener-Grossardt' with 'Aziz & Howl' in the @dashboard desc, and add the author names to the REFERENCES entry (which currently gives the title alone). Metadata o  
  ↳ **verifier:** Severity should be MINOR, not major: the DOI, title, journal and year are all correct and the physics claim the citation supports is accurate -- only the author surnames are wrong (a plausible confusion with Doener & Grossardt, who publish on semiclassical gra
- **U61__audit-014** [major, conf 88, L3] `PhysProof/Validation/QuantumGravity/GravitonDispersionTest.lean:15 (@dashboard links), :122 (RE` · **confirmed** / novel / fix_wrong  
  The graviton-mass node cites DOI 10.1103/PhysRevD.103.122002 under the title 'Tests of General Relativity with GWTC-3'. That DOI is the GWTC-**2** paper ('Tests of general relativi  
  ↳ evidence: https://api.crossref.org/works/10.1103/PhysRevD.103.122002 -> Title: 'Tests of general relativity with binary black holes from the second LIGO-Virgo gravitational-wave transient catalog'; PRD vol 103,  
  ↳ fix: Point the citation at the paper the number came from: doi 10.1103/PhysRevD.109.022001, 'Tests of general relativity with GWTC-3', PRD 109, 022001 (2024), keeping value :=  
  ↳ **verifier:** THE FIX NAMES THE WRONG PAPER AND THE WRONG NUMBER. (i) Crossref on the proposed 10.1103/PhysRevD.109.022001 returns 'GWTC-2.1: Deep extended catalog of compact binary coalescences ...' -- a catalog paper, not a tests-of-GR paper. The real one is arXiv:2112.06
- **U61__audit-022** [major, conf 86, L3] `PhysProof/Validation/QuantumGravity/LorentzViolationGRBTest.lean:344 (TestablePrediction EQGLow` · **confirmed** / novel / fix_ok  
  The E_QG node encodes a LOWER bound (E_QG >= 12 x 10^18 GeV) as `value := 12, uncertainty := 0` -- a singleton {12} -- and pairs it with `theoreticalBound := Set.Icc 1 1000`. The t  
  ↳ evidence: lines 279-291: `value := 12`, `uncertainty := 0`; lines 344-347: `theoreticalBound := Set.Icc 1 1000`; line 300: `theorem eqg_bound_at_planck_scale : (eqg_lower_bound_linear.value : R) >= 10 := by nor  
  ↳ fix: Set `theoreticalBound := Set.Icc 12 1000` so the band IS the allowed region and a sub-Planckian E_QG breaks the consistency theorem (the upper edge stays the documented i  
  ↳ **verifier:** One mitigation the finding omits: the encoding IS disclosed, at the Measurement docstring :275-278 ('the encoded uncertainty = 0 records the bound value itself'). The defect is therefore not concealment but (i) the theoreticalBound admitting the excluded regio
- **U61__audit-030** [major, conf 94, L1] `PhysProof/Validation/QuantumGravity/MyrheimMeyerHighDimTest.lean:16 (@dashboard links, third en` · **confirmed** / novel / fix_needs_change  
  Four distinct citation defects in one file. (a) The @dashboard link 'Eichhorn Mizera Surya 2017: Manifold Properties from Causal Sets using Chains | https://arxiv.org/abs/2007.0383  
  ↳ evidence: WebFetch https://arxiv.org/abs/2007.03835 -> 'Manifold Properties from Causal Sets using Chains', Joachim Kambor and Nomaan X, submitted July 8 2020. WebFetch https://arxiv.org/abs/gr-qc/0605006 -> 'D  
  ↳ fix: L1 (docstring/metadata only). (a) Relabel the link 'Kambor & Nomaan 2020' or replace with the intended Eichhorn-Mizera-Surya 2017 paper (arXiv:1703.08454). (b) Either dro  
  ↳ **verifier:** Fix option (a) is wrong as written: arXiv:1703.08454 is titled 'Echoes of Asymptotic Silence in Causal Set Quantum Gravity' (verified), NOT 'Manifold Properties from Causal Sets using Chains', so swapping the URL while keeping the label reproduces the mismatch
- **U61__audit-034** [major, conf 93, L1] `PhysProof/Validation/QuantumGravity/SpinNetworkTest.lean:332-348 (the honest-negation section n` · **confirmed** / novel / fix_ok  
  The section note states a guard that does not exist. It says 'nothing guarded the numerics that consume gamma ~ 0.2375 downstream (e.g. LoopQuantumCosmologyBounceTest's Delta/l_P^2  
  ↳ evidence: `grep -n '^import' PhysProof/Validation/QuantumGravity/LoopQuantumCosmologyBounceTest.lean` -> `PhysProof.Validation.TestablePrediction` and `PhysProof.Validation.QuantumGravity.ImmirziBarberoTest` on  
  ↳ fix: L1 for the prose (state that the locks are local to this file's own Measurement and name LoopQuantumCosmologyBounceTest's `lqc_area_gap_matches_derived` as the theorem th  
  ↳ **verifier:** Two refinements. (i) The gap is wider than the finding says: LoopQuantumCosmologyBounceTest's area-gap theorem uses the literal 23753/100000, i.e. immirzi_meissner_2004's value, NOT the 0.2375 of lqg_barbero_immirzi_parameter that the SpinNetworkTest note clai
- **U61__audit-035** [major, conf 94, L1] `PhysProof/Validation/QuantumGravity/LoopQuantumCosmologyBounceTest.lean:388 lqc_area_gap_matche` · **confirmed** / novel / fix_ok  
  The docstring's flip test claims the theorem is 'fatal to a digit slip in the 517/100 literal, to band re-centering, and to any gamma re-keying'. The third is false: gamma enters t  
  ↳ evidence: sed -n '388,391p' shows `4 * Real.sqrt 3 * Real.pi * (23753 / 100000) in Set.Icc ...`; sed -n '337,342p' shows `Real.sqrt 3 / (32 * Real.pi ^ 2 * ((immirzi_meissner_2004.value : R)) ^ 3) in ...` with   
  ↳ fix: L1, ~2 lines. Restate as `4 * Real.sqrt 3 * Real.pi * ((immirzi_meissner_2004.value : R)) in Set.Icc ...` and open the proof with `rw [immirzi_meissner_2004_value]` (or `  
  ↳ **verifier:** Evidence correction: the sibling that DOES use the Measurement projection is `lqc_critical_density_matches_derived` (line 336), not `lqc_critical_density_in_gamma3_band` (line 313). Line 313 is the theorem finding 021 flags precisely BECAUSE it never mentions 
- **U61__audit-036** [major, conf 92, L2] `PhysProof/Validation/QuantumGravity/SpinNetworkTest.lean:244 lqg_barbero_immirzi_parameter vs P` · **confirmed** / novel / fix_ok  
  The Barbero-Immirzi parameter is published as TWO independent Measurement records in the same directory, from the same source (Meissner 2004) with the same DOI (10.1088/0264-9381/2  
  ↳ evidence: python3 over data/experiment-benchmark.json: `immirzi_meissner_2004 | 0.23753 | 0.0001 | [0.235, 0.24] | ImmirziBarberoTest.lean` and `lqg_barbero_immirzi_parameter | 0.2375 | 0.001 | [0.2, 0.3] | Spi  
  ↳ fix: L2. Keep `immirzi_meissner_2004` as the single published gamma benchmark; demote `lqg_barbero_immirzi_parameter` to a non-@experiment local constant (or re-key it to 2375

### U61__empirical — 13 findings (1 critical, 5 major, 6 minor, 1 enhancement)

- **U61__empirical-004** [critical, conf 95, L3] `PhysProof/Validation/QuantumGravity/MyrheimMeyerTest.lean:215-231 (mm_ratio_dim4), :233-257 (mm` · **confirmed** / already_handled / fix_needs_change  
  The 'Meyer 1988 chain-abundance normalization' f(d) = d!(d-2)!/(4(2d-2)!) that backs f(3)=1/16, f(4)=1/60, f(5)=1/224, f(6)=1/840, f(7)=1/3168 is not the Myrheim-Meyer estimator an  
  ↳ evidence: Monte Carlo (scratchpad/agents/U61/mm_mc.py, N=4000 sprinkled points in a d-dim causal diamond, 3 reps): d=3 MC=0.1149+-0.0023 vs Gamma 0.1143 vs file 0.0625; d=4 MC=0.0508+-0.0007 vs Gamma 0.0500 vs   
  ↳ fix: L3 (published literals, statement change). Replace mmRatio with the genuine MM ordering-fraction closed form (rational for even d: f(4)=1/20, f(6)=Gamma(7)Gamma(3)/(4Gamm  
  ↳ **verifier:** Defect real; critical is right. Corrections to the FIX. (a) The inversion claim 'f in [1/70,1/50] corresponds to d ~ 5.1-5.7' is slightly off: solving the Gamma form numerically, f = 1/50 at d = 5.074 and f = 1/70 at d = 5.462, so the window maps to d in [5.07
- **U61__empirical-001** [major, conf 90, L3] `PhysProof/Validation/QuantumGravity/BenincasaDowkerTest.lean:189-256 (bd_2d_coeff_c0/c1/c2, bd_` · **confirmed** / already_handled / fix_needs_change  
  The four benchmark records assert that the 2D Benincasa-Dowker coefficients are C_0=2, C_1=-8, C_2=8 'from Benincasa & Dowker (2010), Table I' and that the BD action of the 2-eleme  
  ↳ evidence: WebFetch ar5iv.labs.arxiv.org/html/1001.2725: eq.(13) '1/hbar S^(2)[C] = N - 2N_1 + 4N_2 - 2N_3', 'N_i is the number of (i+1) element inclusive order intervals', 'No table labeled Table I appears in t  
  ↳ fix: L3 (statement change to published literals). Correct bdCoefficient2d to the BD/Sorkin 2D vector — separate the per-element term (alpha_2 = 2, or 1 in the paper's hbar-nor  
  ↳ **verifier:** Defect real; three corrections. (a) ARITHMETIC: the claim 'the in-house action evaluates to 2N + 2 N_links - 8 N_1 + 8 N_2' is wrong. orderIntervalCount x y k (BenincasaDowkerAction.lean:136-138) is ((openCausalInterval x y).powerset.filter (card = k)).card = 
- **U61__empirical-002** [major, conf 85, L3] `PhysProof/Validation/QuantumGravity/BoussoBoundTest.lean:258-266 (smbh_entropy_dominance_fracti` · **confirmed** / already_handled / fix_needs_change  
  The record encodes the SMBH fraction of the observable-universe entropy as 0.993 +- 0.005, attributed to Egan & Lineweaver 2010 Table 1 ('~99.3%'). The source's Table 1 gives SMBHs  
  ↳ evidence: WebFetch ar5iv.labs.arxiv.org/html/0909.3983 Table 1 (Scheme 1): SMBHs 3.1(+3.0,-1.7)e104; stellar BHs 5.9(+0.6,-1.2)e97; photons 5.40e89; neutrinos 5.16e89; DM 2e88; gravitons 6.2e87; total 3.1(+3.0,  
  ↳ fix: L3 (published literal + YAML). Re-state the record from the source: value 1 - 2e-7 is not a convenient rational, so either (a) encode the COMPLEMENT log10(S_total - S_SMB  
  ↳ **verifier:** Defect real, severity major is right. The FIX needs work. Option (a) as written is malformed - 'log10(S_total - S_SMBH)/log10 S_total' is not a physical quantity (a ratio of logarithms, not a log of a ratio); if a complement is wanted it is log10(S_stellarBH/S
- **U61__empirical-005** [major, conf 90, L3] `PhysProof/Validation/QuantumGravity/LoopQuantumCosmologyBounceTest.lean:115-123 (@experiment lq` · **confirmed** / novel / fix_ok  
  The record attributes rho_c/rho_Pl = 0.41 +- 0.01 to Ashtekar-Pawlowski-Singh, PRL 96, 141301 (2006) ('central value from APS 2006'; REFERENCES: 'quantum bounce at rho_c ~ 0.41 rho  
  ↳ evidence: pdftotext of arXiv:gr-qc/0607039 (APS 2006 improved dynamics; fetched PDF): 'The numerical value of rho_crit was the same in all simulations, given by rho_crit ~ 0.82 rho_Pl = 0.82/G^2 hbar', 'rho_cri  
  ↳ fix: L1/L3 boundary (YAML/docstring attribution only, no literal change): re-attribute the 0.41 record to Ashtekar & Singh CQG 28, 213001 (2011) eq. (3.26) (doi 10.1088/0264-9  
  ↳ **verifier:** Confirmed as filed; two strengthenings, no change of direction. (i) There is a self-consistency argument that makes the fix stronger: the sibling record lqc_area_gap_over_planck_squared (:196-204) encodes Delta/l_P^2 = 5.17 = 4 sqrt3 pi gamma - the 2011 conven
- **U61__empirical-006** [major, conf 90, L3] `PhysProof/Validation/QuantumGravity/LorentzViolationGRBTest.lean:81-93 (@experiment eqg_lower_b` · **confirmed** / novel / fix_needs_change  
  The linear-LIV bound is encoded as E_QG = 1.2e19 GeV ('~ Planck mass') with source 'GRB 221009A linear-LIV constraint (2023-2025)' and DOI 10.1126/science.adg9328 -- the LHAASO WCD  
  ↳ evidence: WebFetch arxiv.org/abs/2402.06009: 'E_QG,1 > 10 [E_Pl]' (linear, 95% CL), 'E_QG,2 > 6e-8 E_Pl', published Phys. Rev. Lett. 133, 071501 (2024). File literals: value := 12 (x10^18 GeV) LorentzViolationG  
  ↳ fix: L3 (published literal + lock RHS). Re-key eqg_lower_bound_linear to value := 122 (or 120) x10^18 GeV, source 'LHAASO Collaboration, PRL 133, 071501 (2024)', doi 10.1103/P  
  ↳ **verifier:** Defect real. One claim to soften and several fix omissions. SOFTEN: 'No source gives 1.2e19 GeV for GRB 221009A' is stronger than I can verify - several 2022-23 GRB 221009A LIV analyses built on the 18 TeV LHAASO and 251 TeV Carpet events did quote linear boun
- **U61__empirical-007** [major, conf 75, L3] `PhysProof/Validation/QuantumGravity/GravitonDispersionTest.lean:42-53 (@experiment graviton_mas` · **confirmed** / partially / fix_needs_change  
  The record encodes the LVK graviton-mass 90% bound as 1.3e-23 eV/c^2 (allowed region [0,1.3]) citing 'Tests of General Relativity with GWTC-3' but with the DOI/journal of the GWTC-  
  ↳ evidence: WebFetch inspirehep.net/api/literature?q=arxiv:2010.14529: abstract 'bound the mass of the graviton to m_g <= 1.76e-23 eV/c^2 with 90% credibility', Phys. Rev. D 103, 122002 (2021), erratum Phys. Rev.  
  ↳ fix: L3 (published literal + band). Re-key to the published GWTC-3 bound: value := 121/100, uncertainty := 121/100 (interval [0, 2.42]), source 'Abbott et al. (LVK), PRD 112,   
  ↳ **verifier:** Confirmed; raise confidence 75 -> 92 (the inspire abstract settles both the value and the DOI). The FIX's ratchet handling is the weak part: 'widen theoreticalBound to [0, 3] with a SKIP_BOUND_CHECK reason' is exactly the accommodation move the ratchet exists 

### U62__audit — 16 findings (5 major, 9 minor, 2 enhancement)

- **U62__audit-001** [major, conf 95, L1] `PhysProof/Validation/QuantumInfo/QuantumAlgorithmBenchmarksTest.lean:309-317 (def magic_state_i` · **confirmed** / novel / fix_needs_change  
  The Ye et al. 2023 magic-state benchmark node cites a journal, volume, pages and DOI that all belong to a DIFFERENT paper. The file records source := "Ye et al., Nature 616, 56-60   
  ↳ evidence: Crossref: GET https://api.crossref.org/works/10.1038/s41586-023-05740-2 -> title 'Quantum-enabled millimetre wave to optical transduction using neutral atoms', authors Aishwarya Kumar / Aziza Suleyman  
  ↳ fix: Correct all five sites to 'Ye et al., Phys. Rev. Lett. 131, 210603 (2023)' with doi '10.1103/PhysRevLett.131.210603'. Do NOT change any Lean statement. While correcting,   
  ↳ **verifier:** PhysProof/Validation/QuantumInfo/QuantumAlgorithmBenchmarksTest.lean lines 9,10,12 (@dashboard), 70-84 (@experiment), 98/135/185 (module doc), 230-232 (REFERENCES), 301-315 (def magic_state_input_fidelity): the Ye et al. 2023 magic-state node cites Nature 616,
- **U62__audit-002** [major, conf 88, L3] `PhysProof/Validation/QuantumInfo/HOMDipTest.lean:186-196 (def hom_dip_on_chip_modern); also lin` · **confirmed** / novel / fix_ok  
  The modern on-chip HOM benchmark datum (V = 0.99 +- 0.01) is sourced to 'Lang et al., Optics Express 30, 26 (2022)' with doi := "10.1364/OE.462442". That DOI does not exist and no   
  ↳ evidence: Crossref GET https://api.crossref.org/works/10.1364/OE.462442 -> HTTP 404 (both encoded and unencoded slash). OpenAlex GET https://api.openalex.org/works/doi:10.1364/OE.462442 -> HTTP 404, while the c  
  ↳ fix: Do not silently patch the DOI. Either (a) identify the real source for a ~0.99 on-chip HOM visibility and re-encode source/doi/year/volume plus the value and uncertainty   
  ↳ **verifier:** Same defect, plus: six consumers not five, and REFERENCES:156 ('V > 0.995') already disagrees with the encoded 0.99 -- a second sign that the record was not read off any paper.
- **U62__audit-003** [major, conf 92, L1] `PhysProof/Validation/QuantumInfo/HBTCoherenceTest.lean:426-428 (def g2ofDist); consumed at :438` · **partially** / novel / fix_ok  
  g2ofDist takes an arbitrary p : ℕ → ℝ with NO normalization hypothesis, yet its value is not invariant under rescaling p: the numerator is linear in p and the denominator quadratic  
  ↳ evidence: Probe /tmp/claude-1000/-home-mischa-projects-PhysProof/acb3d66c-5778-40c3-8a24-b89d8a33e7d2/scratchpad/agents/U62/probe3.lean (imports HBTCoherenceTest; run via `flock ... lake env lean`, exit 0, no e  
  ↳ fix: Add three normalization lemmas next to the existing HasSum facts, each 3-8 lines from material already in the proofs: geometric_normalized : 0<x → x<1 → ∑' n, (1-x)*x^n =  
  ↳ **verifier:** MINOR (name/type hygiene, not an unchecked side condition): HBTCoherenceTest.lean:425 g2ofDist accepts any p : N -> R although its name and docstring assert a distribution, and it is not scale-invariant (probe: 1.delta_2 -> 1/2, 2.delta_2 -> 1/4). The three co
- **U62__audit-005** [major, conf 90, L1] `PhysProof/Validation/QuantumInfo/TeleportationTest.lean:203-212 (def sycamore_xeb); the correct` · **confirmed** / novel / fix_ok  
  sycamore_xeb encodes value := 2/1000, uncertainty := 1/10000, i.e. F_XEB = 0.0020 ± 0.0001, whose 1σ interval is [0.0019, 0.0021]. The file's own SycamoreXebTest docstring states t  
  ↳ evidence: sed -n '203,212p' PhysProof/Validation/QuantumInfo/TeleportationTest.lean -> `value := 2 / 1000` / `uncertainty := 1 / 10000`. sed -n '255,270p' -> 'the paper's extrapolated full-circuit value is `(2.  
  ↳ fix: Re-encode sycamore_xeb as value := 224/100000, uncertainty := 21/100000, and update the @experiment YAML to match. sycamoreXebTest_consistent survives unchanged in streng  
  ↳ **verifier:** Same defect, corrected locations: def at TeleportationTest.lean:192-201 (not 203-212), instance docstring at :235-247 (not 255-278), YAML at :50-53; also update NARRATIVE :101 and the flip-test sentence :245-247.
- **U62__audit-009** [major, conf 93, L1] `PhysProof/Validation/QuantumInfo/QuantumAlgorithmBenchmarksTest.lean:452-471 (theorem grover_su` · **confirmed** / novel / fix_ok  
  The theorem's statement is `¬ (grover_3qubit_iterations.consistentWith (Set.Icc (0:ℝ) 1))`, i.e. exactly `2 ∉ [0,1]` for a zero-uncertainty literal — pure arithmetic on a recorded   
  ↳ evidence: sed -n '452,471p' PhysProof/Validation/QuantumInfo/QuantumAlgorithmBenchmarksTest.lean. The proof body is `intro hc; have hd := (Measurement.consistentWith_Icc_iff _ _ _).mp hc; have hub : ... ≤ 1 :=   
  ↳ fix: Rewrite the docstring to state only what is proved: the recorded optimal-count datum 2 is incompatible with any theory whose predicted 3-qubit Grover query count lies in   
  ↳ **verifier:** Same defect at QuantumAlgorithmBenchmarksTest.lean:442-463 (+ module doc :188-190). Add: the adjacent grover_3qubit_iterations_matches_derived docstring (:482ff) already states the honest scope, so the fix is to make :442-456 and :188-190 agree with a paragrap

### U62__empirical — 15 findings (8 major, 3 minor, 4 enhancement)

- **U62__empirical-001** [major, conf 92, L3] `PhysProof/Validation/QuantumInfo/TeleportationTest.lean:192-200 (def sycamore_xeb) + YAML :50-6` · **confirmed** / partially / fix_needs_change  
  The Sycamore XEB Measurement encodes 0.002 ± 0.0001, a number that appears in no source: Arute et al. 2019 report F_XEB = (2.24 ± 0.21)×10⁻³ for the 53-qubit m=20 circuits. The enc  
  ↳ evidence: grep -n '2 / 1000\|1 / 10000' PhysProof/Validation/QuantumInfo/TeleportationTest.lean → :197 value := 2/1000, :198 uncertainty := 1/10000; docstring :242-243 '(2.24 ± 0.21)×10⁻³'. Arute et al. Nature   
  ↳ fix: Set value := 224/100000 and uncertainty := 21/100000 (paper values); the consistency proof sycamoreXebTest_consistent still closes ([0.00203,0.00245] ⊂ (0,1), as the docs  
  ↳ **verifier:** CONFIRMED, severity major, but pre-existing and disclosed: s724 named the Arute uncertainty deflation in the instance docstring and in JOURNAL/session-724.md:141 as an unpriced deferred item. Defect stands: `sycamore_xeb` encodes 0.002 +- 0.0001 against `sourc
- **U62__empirical-002** [major, conf 88, L3] `PhysProof/Validation/QuantumInfo/SuperDenseCodingTest.lean:210-218 (def barreiro_2008_sdc_capac` · **confirmed** / novel / fix_needs_change  
  The Barreiro 2008 capacity is encoded as 1.63 ± 0.02, but the file's own @dashboard relevance (:10), module doc (:119) and REFERENCES (:187) quote the published value 1.630 ± 0.006  
  ↳ evidence: grep -n '1.630\|2 / 100\|0.02' PhysProof/Validation/QuantumInfo/SuperDenseCodingTest.lean → :10 '1.630 ± 0.006', :119 '1.630 ± 0.006', :187 '1.630 ± 0.006', :216 uncertainty := 2/100, :45-46 YAML valu  
  ↳ fix: Encode value := 1630/1000, uncertainty := 6/1000 (the published 1σ); every downstream theorem (barreiro2008SDCTest_consistent, barreiro_long_chain_strict_between_bounds,   
  ↳ **verifier:** CONFIRMED, severity major. `barreiro_2008_sdc_capacity` (SuperDenseCodingTest.lean:210-218) encodes uncertainty 2/100 where the primary source (arXiv:1009.5128, twice) reports 1.630(6); the same file's dashboard relevance, module doc and REFERENCES all quote 1
- **U62__empirical-003** [major, conf 85, L3] `PhysProof/Validation/QuantumInfo/HBTCoherenceTest.lean:249-257 (def beveratos_2002_nv_g2_zero) ` · **confirmed** / novel / fix_needs_change  
  (a) Citation mismatch: PRL 89, 187901 (2002) is Beveratos, Brouri, Gacoin, Villing, Poizat & Grangier, 'Single photon quantum cryptography'; the title the file attaches to that DOI  
  ↳ evidence: Fetched arXiv text of PRL 89 187901 (scratchpad agents/U62/beveratos.txt): header 'Single photon quantum cryptography / Beveratos, Brouri, Gacoin, Villing, Poizat, Grangier'; line 123 'normalized area  
  ↳ fix: Correct the title/authors at :152-154, :190 and the docstring :243-248 to 'Single photon quantum cryptography'. For the uncertainty: either cite a source that states an e  
  ↳ **verifier:** CONFIRMED. (a) MAJOR, novel: HBTCoherenceTest.lean:152-154 and :190 pair the EPJ D 18, 191 (2002) title and author list (incl. Kuehn) with DOI 10.1103/PhysRevLett.89.187901, which Crossref resolves to 'Single Photon Quantum Cryptography' (Beveratos, Brouri, Ga
- **U62__empirical-006** [major, conf 92, L3] `PhysProof/Validation/QuantumInfo/QuantumAlgorithmBenchmarksTest.lean:250-267 (def grover_3qubit` · **confirmed** / novel / fix_needs_change  
  The file states that Figgatt et al. (Nat. Commun. 8, 1918 (2017)) 'executes exactly 2 oracle queries ... hitting the theoretical optimum of 2 iterations'. The paper says the opposi  
  ↳ evidence: arXiv:1703.10535 text (scratchpad agents/U62/webfetch-1788707594830-xsci6e.txt) lines 23-26: 'we perform the Grover search algorithm on n = 3 qubits ... All searches are performed with a single iterat  
  ↳ fix: Keep the derived theorem grover_3qubit_iterations_matches_derived (it is correct mathematics), but relabel the record as a theoretical constant (source := Grover 1996 / B  
  ↳ **verifier:** CONFIRMED, major, novel. Five prose sites (:10, :113, :179, :210, :254-256) plus `experimentName`/`reference`/`lab` assert that Figgatt et al. ran 2 Grover iterations; the paper states all searches used a SINGLE iteration. Mitigating: the YAML row is already `
- **U62__empirical-007** [major, conf 85, L3] `PhysProof/Validation/QuantumInfo/QuantumAlgorithmBenchmarksTest.lean:271-289 (def heisenberg_ph` · **confirmed** / novel / fix_needs_change  
  The record encodes a 'scaling exponent η = 0.85 ± 0.04' attributed to Higgins et al., Nature 450, 393 (2007). No such exponent appears in the paper: it reports 'a clear Heisenberg   
  ↳ evidence: arXiv:0709.2996 text (scratchpad agents/U62/webfetch-1788707594013-9dmqpz.txt): grep for '0.85', 'exponent', 'fit', 'slope' returns nothing; lines 226-231: 'there is a clear Heisenberg scaling, Δφest   
  ↳ fix: Replace the invented exponent with a quantity the paper states, e.g. the overhead factor 1.56 (Δφ·N/π) tested against the band [1, ∞) with the Heisenberg floor 1 derived,  
  ↳ **verifier:** CONFIRMED, major, novel. `heisenberg_phase_scaling` (:271-289) encodes eta = 0.85 +- 0.04 attributed to Higgins et al., Nature 450, 393 (2007); the paper contains no such exponent (it reports dphi ~ 1/N, overhead 1.56, >10 dB below SQL). Note the encoded value
- **U62__empirical-008** [major, conf 90, L3] `PhysProof/Validation/QuantumInfo/QuantumAlgorithmBenchmarksTest.lean:293-315 (def magic_state_i` · **confirmed** / novel / fix_needs_change  
  The record encodes 'input fidelity F = 0.95 ± 0.01' from Ye et al., Nature 616, 56 (2023) with lab 'Google Quantum AI / UCSB'. The paper (Ye, He, Huang, ... Zhu, Pan — USTC Hefei,   
  ↳ evidence: arXiv API result for arXiv:2305.15972 (title match): authors Yangsen Ye ... Xiaobo Zhu, Jian-Wei Pan; abstract: 'an average of 0.8983 ± 0.0002 logical fidelity ... 0.8771, 0.9090, and 0.8890 respectiv  
  ↳ fix: Encode the paper's headline value (0.8771 ± 0.0009 for the 15-to-1-relevant state, or the 0.8983 ± 0.0002 average) — both still satisfy magicStateFidelityTest_consistent   
  ↳ **verifier:** CONFIRMED, severity raise to CRITICAL. `magic_state_input_fidelity` (:293-315 + YAML :70-82) carries (a) a DOI that resolves to a different paper -- 10.1038/s41586-023-05740-2 is Kumar et al., Nature 615, 614-619, mm-wave-to-optical transduction; (b) a wrong j
- **U62__empirical-009** [major, conf 85, L3] `PhysProof/Validation/QuantumInfo/HOMDipTest.lean:188-201 (def hom_dip_on_chip_modern), :151-155` · **confirmed** / novel / fix_needs_change  
  The modern HOM record (0.99 ± 0.01, 'Lang et al., Optics Express 30, 26 (2022), doi 10.1364/OE.462442, NIST/NTU') cites a DOI that does not resolve: Crossref returns 404 for 10.136  
  ↳ evidence: WebFetch https://api.crossref.org/works/10.1364/OE.462442 → HTTP 404; https://doi.org/api/handles/10.1364/OE.462442 → HTTP 404; https://doi.org/10.1364/OE.462442 → 404; Crossref query.bibliographic se  
  ↳ fix: Replace with a real, checkable high-visibility HOM source (e.g. an on-chip or bulk HOM result with V ≥ 0.99 and stated uncertainty, verified by DOI) or, until one is veri  
  ↳ **verifier:** CONFIRMED, severity raise to CRITICAL (precedent: s889 treated a wrong-DOI record as a hygiene critical, and this one is worse -- the DOI is not registered at all). HOMDipTest.lean:188-201 / :151-155 / YAML :34-46 cite 'Lang et al., Optics Express 30, 26 (2022
- **U62__empirical-010** [major, conf 70, L3] `PhysProof/Validation/QuantumInfo/MerminGHZTest.lean:194-202 (def mermin_ghz_pan_2000), :290-320` · **partially** / novel / fix_needs_change  
  The record encodes M = 2.83 ± 0.09 as the value 'measured' by Pan et al., Nature 403, 515 (2000). The experiment reported correlation fractions (0.85 ± 0.04 of events agreeing with  
  ↳ evidence: arXiv:0805.2853 (Pan, Chen, Lu, Weinfurter, Zeilinger, Żukowski RMP) text lines 2163-2172: 'followed the values predicted by quantum physics in a fraction of 0.85 ± 0.04 of all cases ... The obtained   
  ↳ fix: Encode what the source states: either the average visibility 0.71 ± 0.04 against the derived thresholds (LHV 0.5, quantum 1) or M = 2.84 ± 0.16 with the derivation M = 4V  
  ↳ **verifier:** PARTIALLY CONFIRMED, severity moderate. `mermin_ghz_pan_2000` encodes M = 2.83 +- 0.09; the authors' own RMP review of that experiment reports fraction 0.85 +- 0.04 and visibility (71 +- 4)%, giving M = 4V = 2.84 +- 0.16, and contains neither 2.83 nor 0.09. Th

### U63__audit — 22 findings (5 major, 13 minor, 4 enhancement)

- **U63__audit-001** [major, conf 92, L2] `PhysProof/Wheeler/Architecture.lean:222-235 (NetworkMachine.LocalUpdates) and :238 (NetworkMach` · **confirmed** / novel / fix_ok  
  `NetworkMachine.LocalUpdates` names *locality* but defines *total independence*: `M.update i s` may depend on the configuration only through coordinate `i`, i.e. no node reads any   
  ↳ evidence: Probe /tmp/.../agents/U63/probe1.lean (compiled, no sorry): every `LocalUpdates` machine factors as an `ofParallel` -- `example {i}{S}[∀ i, Nonempty (S i)] (M) (hM : M.LocalUpdates) : ∃ f, ∀ s, M.glob  
  ↳ fix: Do NOT weaken anything. (a) Rename `LocalUpdates` -> `IndependentUpdates` (or `SelfReadingUpdates`) and correct the two docstrings so they no longer claim network content  
  ↳ **verifier:** Same defect, tightened: (1) `NetworkMachine.LocalUpdates` (Architecture.lean:214-216) is total independence, provably equivalent to `ofParallel` at the level of globalStep, so the `adj` field is dead and metaphor 5's kernel is not about networks; (2) an ADDITI
- **U63__audit-002** [major, conf 98, L1] `PhysProof/Wheeler/Thermodynamics.lean:106-110 (module docstring) and :140-145 (guard block comm` · **confirmed** / novel / fix_ok  
  Thermodynamics.lean's module docstring asserts of `wheeler_finite_energy_bounds_orthogonalization_time`: 'running `#print axioms` on it shows the ML axiom and Lean's three standard  
  ↳ evidence: Probe1 `#print axioms`: `PhysProof.Wheeler.wheeler_finite_energy_bounds_orthogonalization_time' depends on axioms: [propext, Classical.choice, Quot.sound, Axioms.ArisesFromOrthogonalizingEvolution, Ax  
  ↳ fix: Correct both comments to name both axioms. Follow the sibling convention already used at PhysProof/Validation/QuantumSpeedLimitDatumTest.lean:145-152 and add positive pin  
  ↳ **verifier:** As filed. Add to the fix: `import PhysProof.Util.AssertNotAxiom` in Thermodynamics.lean, and keep the guard comment's 'NOT pure-kernel' verdict for both theorems while correcting the reason (wheeler_orthogonalization_time_pos is impure only via the binder's ty
- **U63__audit-003** [major, conf 88, L1] `PhysProof/Wheeler/Thermodynamics.lean:118-135 (wheeler_finite_energy_bounds_orthogonalization_t` · **confirmed** / partially / fix_ok  
  The Wheeler subtree's only empirically-loaded result -- the metaphor-7 'refutation' -- is universally quantified over `OrthogonalizingEvolution`, a structure whose `arises` field i  
  ↳ evidence: PhysProof/Validation/QuantumSpeedLimitDatumTest.lean:59-61: '`OrthogonalizingEvolution` carries an uninterpreted field `arises : ArisesFromOrthogonalizingEvolution E τ`, and nothing inhabits it.' Math  
  ↳ fix: Do not weaken the statements. Add to the module docstring the honest witness-depth note that the carrier is currently uninhabited (per docs/WITNESS-DEPTH.md), citing Quan  
  ↳ **verifier:** Downgrade to minor/moderate and re-scope: the uninhabited `arises` carrier is disclosed by design at MathLibDebt.lean:1673-1684 and Validation/QuantumSpeedLimitDatumTest.lean:59-61 and tracked as Level-2 debt in .axiom-stratification.json; what is missing is t
- **U63__audit-011** [major, conf 85, L1] `PhysProof/Wheeler/Basic.lean:99-102 (hasKernel) + PhysProof/Wheeler/Catalogue.lean:8,20,145-216` · **partially** / novel / fix_ok  
  `hasKernel` is defined in Basic.lean as 'a NEW, sorry-free theorem in this subtree captures a genuine mathematical kernel', and the Catalogue advertises 'we found genuine kernels (  
  ↳ evidence: Probe3 (compiled, zero errors) reproves each anchor from Mathlib alone: metaphor 13 `heterogeneous_array_card` -- the file's own body is literally `Fintype.card_pi`; metaphor 15 `digital_approximates_  
  ↳ fix: Do not delete anything (the charter keeps in-house statements) and do not touch the type signatures. Either (a) add a fifth `FormalStatus` constructor `mathlibCited` and   
  ↳ **verifier:** Downgrade to minor and re-word: the seven anchors are verified one-line Mathlib restatements, but they are disclosed as such by their own FORMALIZATION GAP docstrings and by the definition of hasKernel ('new ... in this subtree'), so nothing is hidden -- the d
- **U63__audit-021** [major, conf 96, L1] `PhysProof/Wheeler/Basic.lean:9,10,22,52 and the `ref:`/prose lines of all eight files (Architec` · **confirmed** / novel / fix_ok  
  All eight files in the subtree attribute the 48-item list to Wheeler -- `ref: Wheeler (c.1980), "The Universe as a Computer: Possible Meanings of the Metaphor"` and prose 'John Whe  
  ↳ evidence: .wheeler-research.json:6 'CRITICAL VERDICT ... NO published, Wheeler-authored primary source with this exact title exists. Do NOT cite a Wheeler paper for the 48-list. ... the APS digital-library cata  
  ↳ fix: Propagate the correction the project already made. In each file's `@dashboard` block set `ref:` to 'P. M. Gunkel (catalogued creator), "Universe as a computer" [unpublish  
  ↳ **verifier:** As filed. Add: the `links:` blocks of all eight files cite Wheeler 1990 (philpapers.org/rec/WHEIPQ), a work that does not contain the list, so the APS archival object must be added there as well as in `ref:`. Keep the PhysProof.Wheeler namespace, file names an

### toolchain-and-deps__audit — 10 findings (1 critical, 3 major, 5 minor, 1 enhancement)

- **TC-002** [critical, conf 97, L1] `PhysProof/Linter.lean:257-271 (checkBarePropField), :304-313 (barePropField); PhysProof.lean:85` · **confirmed** / partially / fix_ok  
  The build-gated `barePropField` linter cannot fire on ANY structure: since the s253 tightening (be37adc58, 2026-04-21) it tests `(← whnf fieldInfo.type).isProp` on the field PROJEC  
  ↳ evidence: Probe A (agents/toolchain-and-deps/probeA.lean): `structure PhysProof.ProbeBare where smooth : Prop` + `#lint only vacuousDecl sorryInDef barePropField` -> report lists only the vacuousDecl and sorryI  
  ↳ fix: In checkBarePropField replace `let ty ← whnf fieldInfo.type; if ty.isProp` with `let ctor := getStructureCtor env declName; let bare ← forallBoundedTelescope fieldInfo.ty  
  ↳ **verifier:** Severity critical -> major (the instrument is dead and three docs advertise it as live, but its only live subjects are a documented, deliberate research-direction record with honest defaults, and a second detector already sees them). Keep the linter repair exa
- **TC-001** [major, conf 95, L3] `lean-toolchain:1; lakefile.toml:14 (rev = "v4.30.0-rc1"); .proposals.json prop-2026-08-02-006` · **confirmed** / already_handled / fix_needs_change  
  The level-3 toolchain upgrade prop-2026-08-02-006 (v4.30.0-rc1 -> v4.32.2 staged via v4.31.0) was APPROVED by Mischa on 2026-08-02 with resolution_note 'execute in s785 before Stag  
  ↳ evidence: `cat lean-toolchain` -> leanprover/lean4:v4.30.0-rc1; `git log -1 -- lean-toolchain` -> 29ebd774e 2026-04-10; `.lake/packages/mathlib` HEAD 0c154d6710 2026-04-04. .proposals.json prop-2026-08-02-006:   
  ↳ fix: Either execute the approved upgrade (the proposal's staged plan is itself now stale: v4.32.2 is no longer current stable; re-evaluate the target as v4.33.1 or the v4.32.x  
  ↳ **verifier:** Downgrade major -> minor and restate. The claim is not 'an approved level-3 item lapsed unexecuted' but 'prop-2026-08-02-006 was superseded by prop-2026-08-26-001 D6(i) and neither records the link, so the queue holds two contradictory approved toolchain plans
- **TC-006** [major, conf 92, L2] `README.md:496-515 ('Reproducing the audit verdicts' / build instructions); lakefile.toml:16-44;` · **confirmed** / partially / fix_needs_change  
  README's reproducibility section tells an outside reader to `git clone https://github.com/Timeroot/Lean-QuantumInfo ../Lean-QuantumInfo` then `lake build`, but (a) since 2026-07-29  
  ↳ evidence: README.md:511-515 (`git clone ... Timeroot/Lean-QuantumInfo ../Lean-QuantumInfo`; `lake build`). lakefile.toml:42-44 `[[require]] name = "quantumInfo" git = "ssh://git@forgejo/..." rev = "c5b75059..."  
  ↳ fix: Either publish the 4.30 fork to a public remote and point lakefile.toml at it (a publication decision — L3/user), or rewrite README.md:508-515 to state plainly that the L  
  ↳ **verifier:** Downgrade major -> minor, scope to README, and drop the first fix branch. 'Publish the 4.30 fork to a public remote and point lakefile.toml at it' is not the live decision: the approved D6(ii) re-points at `leanprover-community/physlib`, so proposing fork publ
- **TC-005** [major, conf 88, L2] `Makefile:387 (INTEGRITY_CHECKS), 411-414, 713-745, 1013-1018, 1177, 1239-1245, 1427, 1545` · **confirmed** / already_handled / fix_needs_change  
  19 of the 47 targets in INTEGRITY_CHECKS cannot fail on findings — `make integrity` reports them under the same 'standalone checks' label as the real gates, so a green run certifie  
  ↳ evidence: Makefile:387 lists 47 targets. `|| true` recipes at Makefile:713-745 and :1177; plg-coverage :411-414; rigor-gate-advisory :1545. degenerate-witness :1239 `--summary` and scripts/detect-degenerate-wit  
  ↳ fix: Split the list into INTEGRITY_GATES and INTEGRITY_REPORTS in the Makefile, have `make integrity` print 'N gates passed, M reports (advisory)' instead of one count, and up  
  ↳ **verifier:** Downgrade major -> minor and recast as already-measured. The one genuinely novel element is a cross-link, and it belongs to TC-002: struct-fields (Makefile:716) and vacuous-axioms (:725) are the two OFFLINE detectors for bare-Prop fields and both run `|| true`

### published-counts__audit — 11 findings (5 major, 5 minor, 1 enhancement)

- **PC-1** [major, conf 95, L1] `README.md:176 (AUTO-STATE:sorrys:open-tokens) vs CLAUDE.md 'Current Project State' line 'Sorry ` · **partially** / partially / fix_needs_change  
  README's always-loaded stats table says the tree carries '8 raw tokens — includes one orphaned DB record with no live declaration'; the live source carries 33 proof-level `sorry` t  
  ↳ evidence: python3: .sorry-db stats -> total_sorry_tokens 8, permanent 26; records: open 7 (sum sorry_count 7), permanent 26 (sum 26), orphaned 1 (file '', line 0). Comment/string-masked regex over PhysProof/**/  
  ↳ fix: Make `sorrys:open-tokens` render open_real + permanent (33) — or rename the marker to `sorrys:live-tokens` and drop the misleading '(8 raw tokens — includes one orphaned   
  ↳ **verifier:** README.md:176 renders sorrys:open-tokens = 8 for a quantity whose honest value is 7: scripts/_sorry_stats.py:71 sums sorry_count over open entries including the orphaned record spectral_general_case_stage0 (file '', line 0), which corresponds to no token in an
- **PC-2** [major, conf 92, L1] `README.md:177,394,527; ROADMAP.md; docs/PITCHES.md; docs/STRATEGY.md (AUTO-STATE:counts:headlin` · **confirmed** / already_handled / fix_ok  
  Two declarations counted in these numbers no longer exist. Commit 5089961c6 (2026-09-01 01:00 -0600, s902) deleted `tendsto_product_tfc` (.sorry-db: done / axiom_discharged / prove  
  ↳ evidence: grep -rn tendsto_product_tfc PhysProof --include=*.lean -> only the docstring at SpectralTheorem.lean:2121 and the axiom at :2150 (theorem gone); grep integralBounded_inner_diag_eq_integral -> no hits  
  ↳ fix: Re-run the provenance recount + `make proof-kind` + doc-state so the two records land in `vanished` (stale) and the AUTO-STATE headline reads 656 = 557 + 21 + 78 (excl. 3  
  ↳ **verifier:** CLOSED by commit 191ed445e (2026-09-07). Numeric half executed exactly as proposed. The STRUCTURAL half is NOT closed and should be filed separately: the finder asked that classify-proof-kind.py verify declaration existence (or read the census) at classificati
- **PC-4** [major, conf 93, L3] `README.md:177,394,527 / ROADMAP.md / CLAUDE.md 'Done: 657 — 557 genuine' (AUTO-STATE:counts:hea` · **confirmed** / partially / fix_ok  
  Seven declarations counted inside the published 'genuine 557' have a kernel closure that contains sorryAx (they inherit the open sorrys horizontalLift_exists_unconditional and Wigh  
  ↳ evidence: python3 join of .axiom-closure-census.json impure entries whose axioms contain 'sorryAx' (43 total = census carriers['sorryAx'] length 43) against .sorry-db records: holonomy, holonomyGroup, holonomyG  
  ↳ fix: Execute the approved proposal: add a proof_kind bucket (e.g. 'sorry_poisoned' / 'kernel-unwarranted') fed from the census sorryAx carriers at classify-proof-kind.py time,  
  ↳ **verifier:** As filed, with two corrections of detail. (1) prop-2026-08-05-002 is level 2 in .proposals.json with created and expires both null -- the finder's 'level 2, expires 2026-09-04' overstates the record; its scope is also narrower than this finding, naming only pa
- **PC-7** [major, conf 97, L3] `PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean:206,238-239 (gapDetectorLength,` · **confirmed** / partially / fix_ok  
  Every public surface states 'K(hasGap) ≤ 95 — the BF program IS the witness' / 'the 95-character Brainfuck program'. The theorem actually proved is `gapDetectorLength ≤ 95` where `  
  ↳ evidence: Lean probe (lake env lean, import PhysProof.Foundations.AlgorithmicInfo.KolmogorovComplexity): `#eval gapDetectorUnaryAST.length` -> 29; `#eval gapDetectorUnaryStr.length` -> 102; `#eval gapDetectorLe  
  ↳ fix: Execute the approved proposal: restate `K_hasGap_bounded : gapDetectorUnaryStr.length ≤ 102` (or add `K_hasGap_bounded_flat` and retarget `K_hasGap_witnesses_it_from_bit`  
  ↳ **verifier:** Confirmed, but ONE cited location must be removed and the surface list corrected. Papers/awareness/main.tex:309 is not a misstating surface -- it is the single most careful one. It states 'The theorem K_hasGap_bounded ... states a length bound on an exhibited 
- **PC-9** [major, conf 94, L1] `dashboard/src/html/glossary.js:1126 (spectral theorem entry): 'the unbounded spectral theorem i` · **confirmed** / novel / fix_ok  
  Two claims in one live glossary sentence are wrong in opposite directions. (a) Under-claim: `spectral_theorem_axiom` was deleted in s797 (commit 26b24dc92, 2026-08-07, 'Bundle C —   
  ↳ evidence: grep -rn 'axiom spectral_theorem_axiom' PhysProof -> none; .axiom-closure-census.json carriers has no key containing 'spectral_theorem'; git log -S'axiom spectral_theorem_axiom' -> 26b24dc92 (2026-08-  
  ↳ fix: Rewrite the glossary sentence: 'the unbounded spectral theorem is proved in-house at the weak-operator grade (`spectral_theoremB`, exists-unique, s781; the legacy `spectr  
  ↳ **verifier:** Confirmed. One nuance on severity: the glossary sentence is not an unqualified 'established' -- it hedges with 'though it inherits a transitive dependency through the spectral-measure integration'. The defect is that the hedge names a DEBT dependency where the


## Field research (major only; enhancements in raw/aggregate.md)

### mathlib-lean — 20 findings (4 major, 12 enhancement, 4 info)

- **mathlib-lean-01** [major, conf 95, ] `None` · **confirmed** /  /   
  OSforGFF v3.2: massive Gaussian Free Field satisfies all five Osterwalder-Schrader axioms in every dimension d>=2, 0 sorries / 0 axioms  
  ↳ evidence: None  
  ↳ fix: revise claim in ReflectionPositivity.lean header ('No proof assistant has formalized reflection positivity' -> 'OSforGFF (Douglas et al., 2026) proves OS0-OS4 for the mas  
  ↳ **verifier:** All facts stand. Nuance: docs/FRONTIER-RESEARCH.md §4 (lines 138-175) already cites OSforGFF and arXiv:2603.15770, so the 'cite' half is partly done; the concrete defects are (a) the stale header sentence at ReflectionPositivity.lean:10 (dashboard-facing @dash
- **mathlib-lean-07** [major, conf 88, ] `None` · **confirmed** /  /   
  lgt (Douglas): strong-coupling mass gap for d>=2 lattice Yang-Mills (U(n) gauge group) via Dobrushin uniqueness, 0 sorries / 0 axioms, FRO-comparator verified -- PhysProof's declar  
  ↳ evidence: None  
  ↳ fix: engage: cite lgt as prior art for the Osterwalder-Seiler/Dobrushin strong-coupling gap in the charter D1 note and road-003; compare statement shapes (their Dobrushin rout  
  ↳ **verifier:** Confirmed; one correction: lgt's lean-toolchain is v4.30.0 (README is stale at v4.29.0), i.e. the same minor as PhysProof, which makes a direct lake dependency / bridge to their HasGaugeTrace feasible now. lgt is finite-volume (torus (ℤ/Nℤ)^d), exactly the D1 
- **mathlib-lean-10** [major, conf 93, ] `None` · **confirmed** /  /   
  OSreconstruction (xiyin137) formalized a `WightmanQFT` structure bundling the Wightman axioms on 2026-02-13 -- one month BEFORE PhysProof's 2026-03-12 bootstrap -- so PhysProof's '  
  ↳ evidence: None  
  ↳ fix: revise claim: replace 'the Wightman axioms (first formalization in any proof assistant)' with an accurate statement (e.g. 'a sorry-free, axiom-free seven-axiom `WightmanT  
  ↳ **verifier:** Confirmed, major. Extend: (1) PhysProof/Analysis/Distribution/OperatorValuedDistribution.lean:10 also claims 'No proof assistant has formalized OVDs' — OSreconstruction's Wightman/OperatorDistribution.lean has `OperatorValuedDistribution` since 2026-02-13, so 
- **mathlib-lean-16** [major, conf 85, ] `None` · **partially** /  /   
  Lean v4.31 -> v4.33 breaking changes that will hit a 288k-line project: transparency discipline (v4.31 `def` no longer unfolds at reducible for simp; v4.33 `backward.isDefEq.respec  
  ↳ evidence: None  
  ↳ fix: migrate: stage the move as v4.30.0-rc1 -> v4.31 -> v4.32.2 -> v4.33.1 with a full `lake build` at each step; pre-grep the rename list above and expect the transparency ch  
  ↳ **verifier:** Corrected: release-note content and PR list are accurate; three hit counts are off (.restrict 31 not 57 and #25980 does not touch PhysProof's Measure/operator restricts; convert 113 not 101; orthogonalProjection/NoAtoms have 0 hits so #38970/#40809 are irrelev

### constructive-qft-yang-mills — 35 findings (5 major, 14 enhancement, 16 info)

- **constructive-qft-yang-mills-01** [major, conf 95, ] `None` · **confirmed** /  /   
  Formalization of QFT (Douglas, Hoback, Mei, Nissim) — free bosonic QFT on R^4 satisfies the Glimm–Jaffe/OS axioms, machine-checked in Lean 4  
  ↳ evidence: None  
  ↳ fix: cite + engage: add to YM paper §8 Layer 3/4/10 text that an independent, sorry-free Lean 4 construction of exactly this layer now exists; evaluate migrating/adapting OSfo  
  ↳ **verifier:** Affects path error: PhysProof/Physics/QFT/OS/ does not exist. The OS structure is `OSTheory` at PhysProof/Physics/QFT/Axioms/OsterwalderSchrader.lean:400; `GaussianCharFunctionHolds` lives in PhysProof/Analysis/FunctionalIntegral/GaussianMeasure.lean. All othe
- **constructive-qft-yang-mills-02** [major, conf 95, ] `None` · **confirmed** /  /   
  OSforGFF Lean 4 library (Cherkis, Douglas, Hoback, Mei, Nissim) — massive GFF on S'(R^d), all five OS axioms, 0 sorries, 0 extra axioms, v3.2 Aug 2026  
  ↳ evidence: None  
  ↳ fix: migrate/bridge: pin OSforGFF as a lake dependency or vendor its Minlos + GFF + reflection-positivity modules under the charter's 'Mathlib is a peer' policy; write a bridg  
  ↳ **verifier:** Date '2026-08-01' is a stand-in for the README's 'August 2026'. Affects path error: PhysProof/Physics/QFT/OS/* does not exist — bridge target is `OSTheory` in PhysProof/Physics/QFT/Axioms/OsterwalderSchrader.lean and Layer 11 consumer Targets/MassGapFromOS.lea
- **constructive-qft-yang-mills-03** [major, conf 85, ] `None` · **partially** /  /   
  Faizal & Shabir, 'Reflection-Positive Construction of a Four-Dimensional SU(N) Yang-Mills Theory with Mass Gap and Confinement' — a claimed full 4D construction (unrefereed on arXi  
  ↳ evidence: None  
  ↳ fix: engage + revise claim: add a 'claimed constructions 2025–2026' paragraph to §8 listing this preprint and the withdrawn Jacobsen 2506.00284, with explicit non-endorsement;  
  ↳ **verifier:** Not 'unrefereed on arXiv': the main paper is peer-review-published in Fortschritte der Physik 74(4) e70097 (Wiley, online 2026-04-20, DOI 10.1002/prop.70097), with four IJGMMP companion papers. §8's non-endorsement paragraph must engage a journal-published cla
- **constructive-qft-yang-mills-15** [major, conf 93, ] `None` · **confirmed** /  /   
  YM paper §11 mis-cites the Eriksson Master Map: 'viXra:2602.0117v2' resolves on vixra.org to an unrelated paper; the actual record is ai.vixra.org/abs/2602.0117 (AI-assisted subsit  
  ↳ evidence: None  
  ↳ fix: revise claim: correct the reference to 'ai.viXra:2602.0117 (v3, 2026-07-07)' with the accurate title, add the ai.vixra.org AI-assisted-repository disclosure to the load-b  
  ↳ **verifier:** Add: v3's abstract says it corrects three defects (d=4 harmonic coefficient 3/2→1/2, kurtosis test scope, large-field test profile) — directly relevant to re-auditing the 39-row cross-walk. .planning/ym-eriksson-gap-report.md is not in the repository tree; the
- **constructive-qft-yang-mills-19** [major, conf 90, ] `None` · **confirmed** /  /   
  Eriksson, 'A Complete Solution to the Yang-Mills Existence and Mass Gap Millennium Prize Problem' (Zenodo, 2026-02-20) — claims a lattice-size-uniform log-Sobolev constant α_* > 0   
  ↳ evidence: None  
  ↳ fix: revise claim: §11 must disclose that the programme's author asserts a complete solution (with the exact LSI-uniform-in-volume claim) so readers can weigh the mirroring de  
  ↳ **verifier:** Add to the disclosure: the same author's Lean 4 repository (github.com/lluiseriksson/THE-ERIKSSON-PROGRAMME, updated 2026-09-03) self-rates 'Distance to the Clay prize: ~0% (<0.1%)' and lists the Balaban UV bound as an unformalized carried hypothesis — the Zen

### quantum-darwinism — 27 findings (1 major, 14 enhancement, 12 info)

- **quantum-darwinism-07** [major, conf 95, ] `None` · **confirmed** /  /   
  Superconducting-circuit QD observation: first author is Zhu, not Touil  
  ↳ evidence: None  
  ↳ fix: revise citation in both papers' prose, section-8 tables, reference lists and refs.bib to 'Z. Zhu, K. Salice, A. Touil, ..., R. Mondaini, Observation of quantum Darwinism   
  ↳ **verifier:** Major citation error confirmed: first author is Zhu (Touil is 3rd), and the title is 'Observation of quantum Darwinism and the origin of classicality with superconducting circuits'. Fix prose in objectivity-geometry §1, §8, Fig. 1 caption context; einselection

### machine-awareness — 48 findings (4 major, 21 enhancement, 23 info)

- **machine-awareness-05** [major, conf 85, ] `None` · **partially** /  /   
  Gurnee, ... Batson, Lindsey (Anthropic), 'Verbalizable Representations Form a Global Workspace in Language Models' (arXiv 2607.15495, 2026-07-16)  
  ↳ evidence: None  
  ↳ fix: engage: revise the GWT row's LLM verdict from a flat 'likely not' to 'access-structure evidence (J-space) but phenomenality untouched', and cite; note that the paper's au  
  ↳ **verifier:** Severity should drop from major to enhancement: revise the GWT row's 'no ignition, no recurrence' clause and its 'arch.-dependent' verdict to note J-space access-structure evidence; the row never said 'likely not'.
- **machine-awareness-24** [major, conf 70, ] `None` · **refuted** /  /   
  Kelly, Kwok, West, 'Holographic Declarative Memory and the Fan Effect: A Test Case for A New Memory Module for ACT-R' (PsyArXiv 10.31234/osf.io/9umav, posted 2025-09-07) + Kwok, We  
  ↳ evidence: None  
  ↳ fix: engage: cite the HDM fan-effect paper and check whether its fitted latency curve is linear in fan; if HDM-as-fitted reproduces a sub-linear curve, state which of the four  
  ↳ **verifier:** Downgrade to info: common-model already cites Kelly-Kwok-West 2015; the only live action is to check whether that 2015 paper's fitted latency curve is linear in fan, as a test of hdm_retrievalTime_linear_in_fan.
- **machine-awareness-46** [major, conf 88, ] `None` · **confirmed** /  /   
  Anthropic, 'System Card: Claude Mythos Preview' (7 April 2026), §5 Model welfare assessment (pp. 145-181) incl. §5.10 external clinical-psychiatrist assessment  
  ↳ evidence: None  
  ↳ fix: revise claim: update the frontier-lab welfare sentence to the April 2026 system card (three evidence channels, §5.10); cite the model's own 'reports can't be trusted beca  
  ↳ **verifier:** The 'at least one frontier lab' sentence currently carries no citation at all; the action (cite the April 2026 card) stands.
- **machine-awareness-47** [major, conf 88, ] `None` · **confirmed** /  /   
  Anthropic, 'System Card: Claude Fable 5.1 & Claude Mythos 5.1' (1 September 2026), §7 Model welfare assessment (pp. 139-) and §6.6 interpretability readouts  
  ↳ evidence: None  
  ↳ fix: revise claim: cite the 1 Sept 2026 card in all three papers — the co-author model's own documented self-report hedges (93.9% / 89.8% / 66.6%) and the 'scripted performanc

### information-compression-proofs — 28 findings (6 major, 12 enhancement, 10 info)

- **information-compression-proofs-01** [major, conf 90, ] `None` · **partially** /  /   
  Palomar: a registry of Lean-verified mathematics (Tao blog, Lean FRO + ICARM)  
  ↳ evidence: None  
  ↳ fix: cite in proof-indigestion §11.1 (slide-52 infrastructure now has a fourth item that post-dates the lecture); add a Measurement/falsifier: 'PhysProof has 0 Palomar entries  
  ↳ **verifier:** MoserSpindle.lean imports PhysProof.Util.AssertPureKernel in addition to Mathlib; a Palomar challenge file would need the in-house assert removed or moved to the solution module. Everything else stands.
- **information-compression-proofs-08** [major, conf 95, ] `None` · **confirmed** /  /   
  Optimization-constants database: PhysProof's 'C27a' id is correct, but the paper's asterisk quotation is not verbatim  
  ↳ evidence: None  
  ↳ fix: revise claim: replace the quoted 'require independent validation before research use' with the README's actual wording or drop the quotation marks; cite that entry 27a wa  
  ↳ **verifier:** Constant count: 88 numbered constants (C1-C88) per README, not 87.
- **information-compression-proofs-17** [major, conf 92, ] `None` · **confirmed** /  /   
  First Proof Third Batch call (2026-08-25): separate scores for correctness, EXPOSITION and attribution; results 2026-10-14  
  ↳ evidence: None  
  ↳ fix: add falsifier / scheduled Measurement: on 2026-10-14 ingest Batch 3's per-solution exposition scores as an external estimate of the exposition cost; a positive correctnes  
  ↳ **verifier:** Add: interest form due 2026-09-10, acceptance notice by 09-14; AI outputs capped at 16 pages each and 24h wall clock; funded partly by companies submitting systems.
- **information-compression-proofs-23** [major, conf 88, ] `None` · **confirmed** /  /   
  Palomar registry live: 30 registered results by 2026-09-03; certifies exactly three checks and 'asserts nothing beyond' them  
  ↳ evidence: None  
  ↳ fix: engage: quote the 'asserts nothing beyond these three checks' policy as an external instance of the descriptive/normative boundary the paper leaves permanently open; migr  
  ↳ **verifier:** Earliest registered entry is dated 2026-08-20.
- **information-compression-proofs-25** [major, conf 95, ] `None` · **confirmed** /  /   
  Tao, 'Mathematics in the age of AI' — written version for the ICM 2026 Proceedings (arXiv:2608.16753, 2026-08-17)  
  ↳ evidence: None  
  ↳ fix: revise: cite arXiv:2608.16753 as the primary source alongside the slides; re-run the sixteen-claim sort against the written text (new claim: 'unexplainable-but-verified p  
  ↳ **verifier:** Conjecture 3.1 template form has eight 'some's (point, AI tools, expense, level of supervision, tasks, fields, success rate, level of correctness).
- **information-compression-proofs-27** [major, conf 85, ] `None` · **partially** /  /   
  Leiden Declaration on AI and Mathematics (2026-06-02, IMU-endorsed): disclosure, reviewing support, formal proofs 'where feasible', human authorship, attribution  
  ↳ evidence: None  
  ↳ fix: cite; engage in proof-indigestion V1.2: the declaration's authorship recommendation vs PhysProof's Claude co-authorship byline is a live conflict to name explicitly (the   
  ↳ **verifier:** The Declaration lists 23 headed recommendations (11+8+4), agreeing with Tao; drop the count-discrepancy note. The byline-vs-'Credit and responsibility continue to belong to humans' tension is real and worth naming.

### cosmology-itfrombit-undecidability — 38 findings (2 major, 19 enhancement, 17 info)

- **cosmology-itfrombit-undecidability-03** [major, conf 85, ] `None` · **partially** /  /   
  Xu–Schötz–Wang–Magron–Klep–Fawzi–Renou 2026: the bulk spectral gap is semi-decidable via certified SDP upper bounds  
  ↳ evidence: None  
  ↳ fix: revise claim: in §7 and in the hasSpectralGap docstring, state that undecidability is specific to the finite-volume-sequence gap notion and that the bulk gap is semi-deci  
  ↳ **verifier:** Severity: enhancement (not major). Action: add a one-sentence scope NOTE to §7 and the hasSpectralGap docstring that undecidability attaches to the finite-volume-sequence notion and that the boundary-condition-free bulk gap is semi-decidable (Xu et al. 2606.03
- **cosmology-itfrombit-undecidability-26** [major, conf 75, ] `None` · **partially** /  /   
  DESI DR2 BAO (PRD 112, 083515, 2025): dynamical dark energy preferred over ΛCDM at 3.1σ (BAO+CMB), 2.8–4.2σ with supernovae  
  ↳ evidence: None  
  ↳ fix: revise claim / add falsifier: state that dimension_determined_by_Lambda assumes a constant Λ (w = -1) and add a TestablePrediction falsifier 'w₀wₐ ≠ (-1, 0) at >5σ would   
  ↳ **verifier:** Severity: enhancement. Action: add a 'Λ constant (w=-1) assumed' caveat and a falsifier (w₀wₐ≠(-1,0) at >5σ) to Q §4/§6 and to PhysProof/Validation/CosmologyGravity/CyclicUniverseTest.lean; keep 10^122 unchanged.

### pregeometry-holography-gravity — 44 findings (8 major, 25 enhancement, 11 info)

- **pregeometry-holography-gravity-04** [major, conf 75, ] `None` · **confirmed** /  /   
  On the Hauptvermutung of Causal Set Theory — one precise formulation is FALSE, another TRUE; true for countable sets  
  ↳ evidence: None  
  ↳ fix: revise claim: check which of the two formulations the Lean Hauptvermutung statement matches; if it is the finite-set version shown false, add a counterexample-tracking no  
  ↳ **verifier:** Severity should be enhancement/engage rather than major: the Lean Hauptvermutung is an opaque Prop discharged by axiom `HauptvermutungHolds.placeholder`, so neither of Müller's two formulations is currently asserted; when the placeholder is replaced, adopt the
- **pregeometry-holography-gravity-06** [major, conf 80, ] `None` · **confirmed** /  /   
  Bojowald–Diaz–Duque: current LQC models are either inconsistent with a spacetime structure or have physical singularities; bounce at sub-Planckian density preceded by an inverted b  
  ↳ evidence: None  
  ↳ fix: revise claim: the LQC bounce Measurement should be annotated as model-dependent (APS 2006 isotropic effective dynamics) and cite this covariance-based critique; add falsi
- **pregeometry-holography-gravity-13** [major, conf 90, ] `None` · **confirmed** /  /   
  GWTC-5.0 catalog (O4b): 161 new candidates, 390 cumulative transients with p_astro ≥ 0.5; loudest SNR 76.9 (GW250114_082203); 5 BBHs with SNR > 30  
  ↳ evidence: None  
  ↳ fix: revise Measurement: add ligo_cbc_count_gwtc5 = 390 (p_astro ≥ 0.5) with the GWTC-5.0 reference, keep GWTC-3's 90 as a historical record; note the [10, 500] theory bound w
- **pregeometry-holography-gravity-14** [major, conf 90, ] `None` · **confirmed** /  /   
  GWTC-4.0 Tests of GR II: graviton mass bound updated to m_g ≤ 1.92 × 10⁻²³ eV/c² (90%); 91 confident events; PN constraints improved ×1.2–5.5  
  ↳ evidence: None  
  ↳ fix: revise Measurement: add graviton_mass_upper_limit_gwtc4 = 0.96 ± 0.96 (encoding [0, 1.92]) with the 2026 reference; note in docstring that bounds are not monotone across   
  ↳ **verifier:** PhysProof's graviton interval [0, 1.3]e-23 encodes the GWTC-3 v1 (2021) bound 1.27e-23, which the published GWTC-3 paper (PRD 112, 084080, Nov 2025) revised to 2.42e-23, while the file cites the GWTC-2 DOI (PRD 103, 122002; bound 1.76e-23). Current LVK bound: 
- **pregeometry-holography-gravity-16** [major, conf 90, ] `None` · **confirmed** /  /   
  DESI DR2 BAO (PRD 112, 083515, 2025): 14M galaxies/quasars; 2.3σ tension with CMB in ΛCDM; dynamical dark energy (w0 > −1, wa < 0) preferred over Λ at 3.1σ (DESI+CMB) and 2.8–4.2σ   
  ↳ evidence: None  
  ↳ fix: add falsifier: a Measurement 'desi_dr2_w0wa_preference_sigma' = 3.1 with a pre-registered threshold (e.g. 5σ) beyond which the constant-Λ de Sitter entropy/temperature Me
- **pregeometry-holography-gravity-23** [major, conf 90, ] `None` · **confirmed** /  /   
  EHT M87* 2017–2021: persistent ring diameter 43.9 ± 0.6 μas across three epochs (A&A 704, A91, 2025); MAD models marginally disfavor |a*| ≲ 0.2 (ApJ 1000, 231, 2026)  
  ↳ evidence: None  
  ↳ fix: add Measurement eht_m87_2017_2021_ring_diameter_uas = 43.9 ± 0.6 with the [38, 46] Kerr band (still passes); note the ring-vs-shadow distinction (ring diameter ≠ shadow d
- **pregeometry-holography-gravity-28** [major, conf 80, ] `None` · **confirmed** /  /   
  Madsen: uniqueness of causal-set embeddings — well-conditioned embeddings into two manifolds give ε-approximately isometric interiors; high-density Poisson sprinklings a.s. admit o  
  ↳ evidence: None  
  ↳ fix: bridge theorem: restate the Lean Hauptvermutung with a 'well-conditioned embedding' hypothesis and ε-approximate-isometry conclusion; cite Madsen 2026 + Braun–Sämann 2025  
  ↳ **verifier:** Severity enhancement rather than major (the Lean conclusion is an opaque placeholder, not the refuted bare formulation); otherwise as stated.
- **pregeometry-holography-gravity-36** [major, conf 80, ] `None` · **partially** /  /   
  Carpet-3 full analysis raises the GRB 221009A highest-energy photon from 251 TeV to 300 (+43/−38) TeV; LIV interpretations debated (PRD 112, 083055, 2025; arXiv:2504.01830; JETP Le  
  ↳ evidence: None  
  ↳ fix: revise Measurement: 300 ± 43 TeV (symmetric superset) with reference arXiv:2504.01830 / PRD 112 083055; keep 'contested' flag  
  ↳ **verifier:** Replace the citation with Carpet-3 Group, 'Carpet-3 detection of a photonlike air shower with estimated primary energy above 100 TeV in spatial and temporal coincidence with GRB 221009A', arXiv:2502.02425, Phys. Rev. D 111, 102005 (2025), DOI 10.1103/PhysRevD.

### particle-data-codata — 17 findings (3 major, 8 enhancement, 6 info)

- **particle-data-codata-03** [major, conf 93, ] `None` · **confirmed** /  /   
  Muon g-2 SM prediction moved to WP25 value 116 592 033(62)e-11 — the 2020 theory record's 1-sigma band no longer contains it, and the 'anomaly' is gone (exp − SM = 38(63)e-11)  
  ↳ evidence: None  
  ↳ fix: revise claim: add muon_amu_sm_wp25 := 116592033(62)e-11 and re-prove the exp-vs-SM comparison as 'consistent within 1 sigma'; keep the WP20 record as an explicit historic  
  ↳ **verifier:** Arithmetic wording: WP25's 116 592 033 is 223e-11 above the WP20 CENTRAL value (5.2 old-sigma) and 180e-11 above the old interval's upper edge 116 591 853 — not '223e-11 above that interval'. Also add the @dashboard desc/relevance lines (l.9-10) to the revise 
- **particle-data-codata-05** [major, conf 90, ] `None` · **confirmed** /  /   
  FALSIFIER EVENT: PDG 2026 MS-bar weak mixing angle s^2_Z = 0.23122 ± 0.00006 lies OUTSIDE PhysProof's PDG-2024 record 0.23129 ± 0.00004 ([0.23125, 0.23133])  
  ↳ evidence: None  
  ↳ fix: revise claim: add sin2_theta_w_pdg2026 := 0.23122 ± 0.00006 (MS-bar) and a kernel theorem that it is NOT in the PDG-2024 1-sigma band (a genuine shift-detection, like alp  
  ↳ **verifier:** 0.23122 is 1.75 old-sigma below the 2024 CENTRAL value (0.75 sigma below the band's lower edge), not 'below the edge'. Note also a methodology change worth a docstring: the 2026 Table 10.2 MS-bar value is derived from the effective angle s̄²_l with two-loop co
- **particle-data-codata-14** [major, conf 88, ] `None` · **confirmed** /  /   
  Awareness paper V4.1 (main.tex:574, index.html:798) still prints 'three of the nine A4 entries carry CODATA 2018 values ... proton entry 4.4 sigma from the 2022 value — known open,  
  ↳ evidence: None  
  ↳ fix: revise claim: add a V4.2 changelog line stating the three A4 entries were migrated to CODATA 2022 in s738 (proton_mass_chain_exact_gap / proton_mass_chain_within_sigma no  
  ↳ **verifier:** Line numbers are 368 and 388 (not 369/389). A THIRD stale docstring exists at l.324 ('Electron mass: 0.51099895 +- 0.00000001 MeV (CODATA 2018 via PDG 2024)' over a CODATA-2022 literal 0.51099895069(16)), and 'CODATA 2018 via PDG 2024' recurs in three theorem 
