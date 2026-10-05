# c01 fidelity / duplication / novelty checkpoint (2026-10-04)

## Fidelity: FAITHFUL (one concrete machine)
Paper S1, txt lines 41-43: "Unfortunately there is no general way of finding the shortest program computing any given data 23), 25), 70), 71)."
Refs 23 = Kolmogorov "Three approaches..." (txt:544), 25 = Li & Vitanyi (txt:549); 70, 71 not located in the two-column text (not checked).
- Closest formal match is the finder form: no_computable_shortest_program_finder (c01.lean:261) and no_computable_near_shortest_program (c01.lean:244). Kc_not_computable (c01.lean:62) is the standard textbook reading of the same sentence.
- No fault in the paper is claimed; the sentence is correct and the statement compiles it.
- Gaps to disclose: one machine (Mathlib Nat.Partrec.Code on input 0), size = code index (bitLen for length); the paper means a universal machine and program length. The bridge to in-tree K is only on the image of unary dataOf.

## Duplicate in tree: NONE
Searches (git grep -i over PhysProof/): not_computable, uncomputab, incomputab, "¬ Computable", "¬ ComputablePred", Berry, Chaitin, fixed_point₂, Nat.rfind, "shortest program", "minimal program", K_U, optimal_compressor_unrealizable.
Nearest neighbours, none the same content:
- Foundations/AlgorithmicInfo/KolmogorovComplexity.lean:320 K_not_computable: no Computable in its type; docstring :313-316 says the full theorem "is NOT yet formalized and remains an open target".
- Foundations/Interpretability/VerificationAsymmetry.lean:237 certificate_search_uncomputable = halting problem (different predicate).
- Foundations/Cognition/BisimUndecidable.lean:103 (Rice-style, unrelated predicate).
- Foundations/Awareness/FixedPoint.lean:190 mentions fixed_point₂ (different use).
- Foundations/Metatheory/CompressionIntelligence.lean:462 optimal_compressor_unrealizable: permanent sorry, "DO NOT DISCHARGE"; register row :154/:256 optimalCompressorIsIdeal -> permanentGap cites K_not_computable.

## Mathlib overlap: NONE as a statement
grep -rli kolmogorov over .lake/packages/mathlib/Mathlib: only probability/topology hits (Kolmogorov extension, 0-1 law, T0), no complexity file. Ingredients only: Computability/PartrecCode.lean:1023 fixed_point₂, Computability/Halting.lean:209 rice, :241 halting_problem. Not a one-liner.

## Prior art: TEXTBOOK; prior machine-checked proofs exist, including in Lean 4
- Kolmogorov 1965; Li & Vitanyi Sec. 2.x (section number not verified; the tree's own L&V citations are flagged in lit/citation_hygiene.md:91-93).
- HOL4: Catt & Norrish, "On the Formalisation of Kolmogorov Complexity", CPP 2021; abstract page fetched (trustworthy.systems), states uncomputability is proved.
- Coq: Forster, Kunze, Lauermann, "Synthetic Kolmogorov Complexity in Coq", ITP 2022, LIPIcs 237, 12:1-12:19, doi 10.4230/LIPIcs.ITP.2022.12; DROPS page FETCHED, abstract claims "a proof of uncomputability of Kolmogorov complexity". (Was unfetched in the candidate; now verified.)
- Lean 4: AlexeyMilovanov/kolmogorov_complexity on Reservoir (github.com/AlexeyMilovanov/kolmogorov-complexity-lean); Reservoir page fetched; it lists "uncomputability results for natural-number complexity" on Mathlib's computability library. Repo source NOT inspected, theorem statement not compared.
=> Do not claim "first Lean formalisation". Honest claim: first in THIS tree, closing the tree's own named open target.

## Honest-count bucket: GENUINE
No hypotheses, Computable in the type, axioms propext/Classical.choice/Quot.sound (c01.out), no sorry. Not conditional-form, not axiom-discharged, not vacuous.
Register verdict: provenInHouse for the one-machine statement. The compression-intelligence row optimalCompressorIsIdeal -> permanentGap should NOT be flipped by this alone: its permanent sorry is about "Kolmogorov-optimal / realizable", which c01 does not formalise. Owner decision.

## Numbers
None empirical. "2*Kc x + 1" and bitLen = log2(p+1) are mathematical, kernel-checked. Measurement discipline: n/a.

## Not done by me
c01.lean not recompiled (relied on c01.out and prober); mutant not re-run.
DONE
