# c03 fidelity / duplication / novelty checkpoint (2026-10-04)

## Recompile
c03.lean recompiled by me: exit 0, 22 axiom lines all [propext, Classical.choice, Quot.sound], 0 error/sorry lines; grep for sorry / native_decide / ^axiom in the source: none.

## Fidelity: SPLIT. Headline = about-the-paper-not-in-it; companions = adjacent
Paper sentences (txt line numbers, left/right column read separately):
- S3.4, txt:169-175 (left col): "as the learning agent improves its compression algorithm, formerly apparently random data parts become subjectively more regular and beautiful, requiring fewer and fewer bits for their encoding. As long as this process is not over the data remains interesting and rewarding."
- S3.6, txt:175-181 (right col): "It will get bored by things that already are compressible. It will also get bored by things that are currently incompressible but will apparently remain so, given the experience so far, or where the costs of making them compressible exceed those of making other things compressible, etc."
- S6, txt:446-448 (right col): "Is the reward indeed strongest when the predictions are improving most rapidly? Does the intrinsic reward indeed vanish as the predictions become perfect or do not improve any more?"
Verdicts per statement:
- Kt_antitone, eventually_boring, total_interest(_limit): ADJACENT to S3.4. They hold for ONE designer-chosen observer (exhaustive search over Nat.Partrec.Code indices, step budget t, constant-code fallback). The paper's observer is an adaptive learning compressor; its code length need not be monotone and need not reach K. "interest" is the designer's discrete reading of eq. (1).
- S6 sentence: it is a proposed experiment on human subjects ("test subjects ... quantify their intrinsic rewards"). eventually_boring does not answer it; it shows the definition makes reward zero once code length stops falling, which is true by definition of interest (Kt t = Kt (t+1) -> 0). Do NOT write "gives the S6 question a kernel-checked answer".
- no_computable_boredom_time, permanent_boredom_undecidable: ABOUT-THE-PAPER-NOT-IN-IT. The paper nowhere asserts that boredom is undecidable or that the last improvement has no computable bound. Charitable reading of "apparently ... given the experience so far" (S3.6): a hedge about the agent's heuristic expectation of future progress, inside a sentence that also lists a cost comparison. The claim "the word 'apparently' cannot be removed" is the designer's gloss; for a fixed-capacity adaptive compressor (the paper's S4 neural predictors) permanence may well be decidable. The theorem supports the hedge only for the ideal exhaustive observer.
- The nearest sentence the paper DOES assert is S1 txt:41-43 "there is no general way of finding the shortest program" - that is c01's sentence; c03's headline is a corollary of c01 (permanent_iff_eq_Kc, c03.lean:441: bored-for-good at s <-> Kt s x = Kc x).
- No fault in the paper is claimed by c03. None found.
Naming hazard: `Kt` collides with Levin's Kt (K + log t), which the long version cites (arXiv 0812.4360v2 src txt:991, 1135). Rename (e.g. Kstep) before landing.

## Duplicate in tree: NONE as a statement; two neighbours
Searches (git grep -i over PhysProof/): upper.?semi.?comput, UpperSemicomputable, semicomputable, descentLen, boredom, boring, evaln_mono, time.bounded, resource.bounded, Levin, limit.computable, modulus of convergence, not_computable, uncomputab, evaln, Nat.Partrec.Code, ComputablePred, rfind, "def (Kt|Kc|interest|printsWithin)".
- No in-tree def named Kt/Kc/interest/printsWithin. descentLen exists only in META maps/computability.md:28-47 (not in tree).
- Foundations/Interpretability/VerificationAsymmetry.lean:237 certificate_search_uncomputable and :355 verification_asymmetry (reused at Foundations/Complexity/BoundedVerificationAsymmetry.lean:379-382): "evaln computable AND halting undecidable". Same shape (bounded check computable, unbounded question not), different predicate; equivalent in Turing degree to c03's wall. Not a duplicate, but the same wall the tree already owns once.
- Foundations/Cognition/SuperTuring.lean:326 no_finite_test_certifies_aperiodicity: "no finite test certifies no further regularity" for streams; same moral, different mathematics (no computability notion).
- Foundations/AlgorithmicInfo/KolmogorovComplexity.lean:320 K_not_computable: no Computable in type; docstring :313-316 says the full theorem is not formalized. AlgorithmicProbability.lean:417-423 mentions lower semicomputability in prose only.
- ComputableAnalysis/ComputableReal.lean:166-169 cauchy_rate = in-tree "modulus" notion; c03 is the N-valued statement that K has an approximation without one. No theorem there overlaps.

## Mathlib overlap: NONE as a statement
grep -rli "kolmogorov complexity|semicomputable" over .lake/packages/mathlib/Mathlib: no files. Ingredients only: Computability/PartrecCode.lean:613 evaln_mono, :652 evaln_sound, :691 evaln_complete, :923 primrec_evaln; Computability/Halting.lean:209 rice, :241 halting_problem. Not a one-liner (needs c01's fixed-point argument).

## Prior art: TEXTBOOK content, NEW PACKAGING
- "K is upper semicomputable (approximable from above by step-bounded search) and has no computable modulus / no computable nontrivial lower bound": standard (Zvonkin & Levin 1970; Li & Vitanyi ch. 2). UNFETCHED: web tools hit the session limit during this pass; theorem numbers not verified; the tree's own L&V citations are flagged in lit/citation_hygiene.md:91-93.
- "decider for permanence -> computable modulus -> K computable" is the standard limit-lemma argument; folklore.
- Prior machine-checked K uncomputability (HOL4 Catt-Norrish CPP 2021; Coq Forster-Kunze-Lauermann ITP 2022; a Lean 4 repo) is recorded in verdicts/c01_fidelity.md; whether any of them states upper semicomputability / no-modulus: NOT CHECKED.
- Schmidhuber's long version (lit/src_arxiv_0812.4360v2.txt:935-968) itself says the optimal scheme "is not computable in finite time" / "limit-computable", so the phenomenon is acknowledged by the author; the boredom phrasing is ours.
=> Do not claim novelty of mathematics. Honest claim: first in this tree; new vocabulary on a textbook fact.

## Honest-count bucket: GENUINE (if landed with c01)
No hypotheses, no axioms beyond the standard three, no sorry; not conditional-form, not axiom-discharged, not vacuous (control boredom_time_exists_noncomputably c03.lean:418; interest_infinitely_often :349).
Caveats: eventually_boring and total_interest are near-definitional (telescoping + antitone); count the headline pair, not twelve. Depends on c01 (Kc_not_computable is copied into c03.lean:71; must be imported, not duplicated, at landing).
Register verdict: provenInHouse for "the exhaustive step-bounded observer"; any register row about Schmidhuber's adaptive agent's boredom stays open/modelled, not proven.

## Numbers
None empirical in the statement. Datum "1" in interest_nontrivial and bitLen = log2(p+1) are mathematical, kernel-checked. Measurement discipline: n/a.

## Not done
Web prior-art fetch (session limit). Mutant/control not re-run beyond recompile.
DONE
