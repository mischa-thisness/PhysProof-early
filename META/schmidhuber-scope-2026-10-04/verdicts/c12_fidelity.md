# c12 fidelity / duplication / novelty skeptic (2026-10-04)

## Fidelity (per part)
- (i) sign: FAITHFUL as a correction of a printed sentence. SICE txt:120-123 "we may identify the time-dependent, subjective beauty B(D | O, t) ... as being proportional to the number of bits required to encode D"; txt:167-173 eq.(1) "I(D | O, t) = dB(D | O, t)/dt, the first derivative of subjective beauty: as the learning agent improves its compression algorithm ... requiring fewer and fewer bits for their encoding. As long as this process is not over the data remains interesting and rewarding."
  Charitable read: "proportional" tolerates a negative constant, and the same section (txt:136-141) says the subjectively most beautiful pattern has the simplest/shortest description, so intent is unambiguous. The fault survives only as a wording slip (sign_trilemma_tight in the probe itself shows all three sentences are needed). 2010 wording "is the negative number of bits required to encode D" VERIFIED by me in lit/src_ieee_tamd_2010_preprint.txt:309-313 (right column).
- (ii) derivative: ADJACENT, fault largely dissolves. Same paragraph, txt:174-176: "Appendices of previous papers 54), 60) describe details of discrete time implementations of this concept." The paper never says B is integer-valued in continuous time; long version and 2010 print "~" not "=" (per lit/formal_framework.md:265-266, not re-checked by me). Pedantry.
- (iii) three conventions: ABOUT-THE-PAPER-NOT-IN-IT. SICE has no C(p,h), no old-compressor-on-new-history formula; only principle 3 prose (txt:104-107 "whenever it learns to reduce the number of bits required to encode the historic data, generate an intrinsic reward signal"). The three "views" are in-house constructions; the long version's eq.(6) (lit/src_arxiv_0812.4360v2.txt:884-901) evaluates both compressors on the SAME h_old, which avoids the question entirely.
- (iv) reward in its own history: ABOUT-THE-PAPER-NOT-IN-IT for SICE. SICE only says "store the entire raw history of actions and sensory observations including reward signals" (txt:77-78); grep of SICE text for r_int / eq.(5) forms: none. The self-reference is in the long version eq.(5) only, and that paper's own algorithm (eq. 6) is the delayed scheme. A, B witnesses are invented, not derived from a compressor. No claim of the paper is refuted.
- Overall: adjacent (one faithful wording correction + three in-house observations).

## Duplicate in tree
None found. git grep -i over PhysProof/ for: "compression progress|interestingness|totalProgress|frozenView|adaptiveView|prequential|intrinsic reward|Schmidhuber" -> only AlgorithmicProbability.lean:11,17,59,69,106,146 (Schmidhuber 2000 citations, unrelated). "HasDerivAt.*(ℤ|Int.cast)|locally_const|IsLocallyConstant" -> only Algebra/LieGroup/CompactSimple.lean:1235-1236 (unrelated use). "∃! r : ℕ → ..., r 0 =" recursion-uniqueness pattern -> none.
Intra-scope duplication: totalProgress_telescope restates probes/instrument_00_telescoping.lean (and merged_01_accounting_core per the prober) -- must be single-sourced if merged.

## Mathlib overlap
- (i) one-liners: monotone_nat_of_le_succ / antitone_nat_of_succ_le (many uses, e.g. Mathlib/Algebra/Order/Monoid/Unbundled/Pow.lean:63), mul_pos_iff, sub_pos.
- (ii) no exact lemma for an integer-VALUED function found (grep only: Deriv/Basic.lean:798 deriv_intCast is the constant cast). It is a 3-step corollary of HasDerivAt.continuousAt + discreteness of ℤ + HasDerivAt.congr_of_eventuallyEq (Deriv/Basic.lean:612) + hasDerivAt_const. No exact?/Loogle run.
- (iii) Finset.sum_range_succ / telescoping lemmas.
- (iv) sync_reward_unique_of_contraction is Banach: Mathlib/Topology/MetricSpace/Contracting.lean:94 (exists_fixedPoint), :256 (fixedPoint_unique'). delayed_reward_exists_unique = recursion theorem on ℕ (course-of-values); no packaged Mathlib lemma of this exact shape found (grep only), but it is textbook.

## Prior art
- Textbook: (ii) differentiable integer-valued function is locally constant; (iv) Banach fixed point, recursion theorem, liar-style fixed-point failure.
- Folklore: (i) sign of beauty; author's own 2010 TAMD wording already fixes it (verified in preprint text, not flagged there as a correction).
- (iii): description-dependence of prequential vs two-part code length is standard MDL (Blier-Ollivier 2018 per lit/prior_art.md:11-15); its application to Schmidhuber's reward not found in print by the lit digest (lit/prior_art.md:229-233); I ran no new web search -> "not found, not searched further".
- Grade: new-packaging (of textbook facts as an errata sheet).

## Honest-count bucket
All 33 theorems: genuine in the scanner sense (no sorry, kernel axioms only, per probes/c12.out; I re-read the tail, did not recompile). But warrant: the existentials in (iv) are inhabitation-only relative to the paper (witnesses invented); (iii) is a theorem about in-house defs. No conditional-form, no vacuous hypothesis (prober controls exist). Register verdict: correctedInHouse for (i) only; (ii)-(iv) should be labelled in-house convention lemmas / remarks, not "compiled from the paper" and not counted as paper-refutations.

## Numbers
- 13/12 in same_predictions_two_rewards: exact arithmetic on an invented toy (ℓ s i = 1/(s+1), n=3): (1-1/4)+(1/2-1/4)+(1/3-1/4)=13/12. Hand-verified; not an empirical number, no primary source. No Measurement applies.
- No other numbers.

## Verdict suggestion
Keep as a ~60-100 line "Conventions" preamble (sign lemma + forward difference + delayed-reward well-posedness), not as a headline "new proof". Drop or demote (ii) and the sync_* witnesses to remarks; single-source the telescoping identity; fix the (iii) prose per the prober. Honest label: errata + conventions, one wording slip the author himself fixed in 2010.
DONE
