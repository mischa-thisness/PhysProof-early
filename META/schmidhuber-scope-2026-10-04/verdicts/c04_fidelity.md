# c04 fidelity / duplication / novelty checkpoint (2026-10-04)

## Paper sentences located (sicejl_48_21.txt)
- txt:59-61 (S2 principle 3): "generate an intrinsic reward signal or curiosity reward signal in proportion to the compression progress, that is, the number of saved bits."
- txt:64-74 (S2 principle 4): "Let the action selector or controller use a general Reinforcement Learning (RL) algorithm ... to maximize expected reward, including intrinsic curiosity reward. ... In other words, it will try to maximize the steepness of the compressor's learning curve."
- txt:121-126 (S2.1): "An inherent assumption of this approach is that in realistic worlds a better explanation of the past can only help to better predict the future, and to accelerate the search for solutions to externally given tasks, ignoring the possibility that curiosity may actually be harmful and 'kill the cat.'"
- grep "discount" over the SICE text: 0 hits. The short paper never states a discount or a horizon for the intrinsic objective (S2.1 txt:~98 says "maximize the future reward expected until the end of its possibly finite lifetime" for the external RL problem).

## Fidelity: ABOUT-THE-PAPER-NOT-IN-IT (reward definition faithful; the theorems are facts about it the paper never asserts)
- Faithful part: the summand C t (t+1) - C (t+1) (t+1) is principle 3 ("the number of saved bits", txt:59-61) with the long version's eq. (5)/(6) indexing, f(a,b)=a-b (lit/formal_framework.md:205-216).
- The SICE paper contains no summed reward, no lifetime total, no conservation law, no statement about schedules. Conservation law, procrastination, sandbagging, forget-relearn, discount iff: all are facts about the framework, not compiled sentences.
- "S2.1's assumption is exactly hhelp" (candidate risk field) is an OVER-READING. txt:121-126 is about curiosity helping prediction and EXTERNAL tasks ("accelerate the search for solutions to externally given tasks"; "curiosity may actually be harmful"). hhelp says each intermediate compressor codes the next symbol no worse than the INITIAL compressor. Neighbour, not the same claim. Say "a formal neighbour of S2.1".
- Does the claimed fault ("principle 4 is well-posed only with a discount") survive a charitable reading? NO, not as a fault of the paper:
  (i) txt:~70 "Formal details are left to the Appendices of previous papers"; the long version prints "(discounted) sum" (lit/src_arxiv_0812.4360v2.txt:570-572) and the 1991 report has an explicit 0 <= gamma < 1 (lit/formal_framework.md:374-376).
  (ii) the controller selects ACTIONS (data), not the compressor's update schedule; lazySchedule is not a move available to it (the candidate's own risk field says this).
  (iii) the paper's history includes the reward signal itself (lit/formal_framework.md:460); the theorems treat the stream as exogenous.
  What survives: a property of the reward DEFINITION on a passive stream. Honest wording: "undiscounted lifetime compression-progress reward is not monotone in learning speed; the short paper does not state the discount its sources use".
- Naming: "regret" in lifetime_reward_eq_regret is loss against the learner's OWN FINAL predictor q n, not the standard best-comparator-in-class regret; it can be negative. Rename or qualify.

## Duplicate in tree: NONE
git grep -i over PhysProof/ : prequential 0; regret 0; procrastinat 0; sandbag 0; "compression progress|compressionProgress" 0; "learning curve" 0; "intrinsic reward" 0; hindsight 1 (unrelated, AnalyticVector.lean:4532); sum_range_sub 0; telescop 68 (spectral/analytic-vector uses, first 8 inspected, none about code lengths; remainder not inspected); curiosity|Schmidhuber 9 (AlgorithmicProbability.lean:11,17,59,69,106,146 cite Schmidhuber 2000 only).
Reused, not duplicated: infoContent, crossEntropy_eq_H_add_kl (CrossEntropyKL.lean:186), klDivD_self (:242).

## Mathlib overlap: the conservation law IS a one-liner from Finset.sum_range_sub
- probes/c04_fidelity_mathlib_overlap.lean (COMPILED, exit 0, .out empty): reward_add_onlineSaving_eq_hindsightGain = Finset.sum_range_sub at g t := C 0 t - C t t, after sum_add_distrib + abel. instrument_00 = same lemma at g t := C t t.
- Finset.sum_range_sub is the to_additive of prod_range_div (Mathlib/Algebra/BigOperators/Intervals.lean, used at :233,:259; declaration line not located).
- procrastination = Finset.sum_le_sum on top of that. No Mathlib regret/prequential theory (grep -rli "regret|prequential" Mathlib: no hits).
=> The headline theorem is a relabelled telescoping sum. Content is in the reading, not the proof.

## Prior art: NEW-PACKAGING (elementary; components textbook/in print; joining statement not found, weak evidence)
From lit/prior_art.md (I did not re-fetch):
- Fixed-data telescoping, in Lean 4: Mittal & Gupta 2026, arXiv:2606.11417v1, Thm 1 / cumCP_telescope (prior_art.md:178-189, FETCHED by lit agent, their Lean source not inspected). They also print forgetting/relearning farming for CLIPPED progress and that stream scoring "destroys the fixed potential". forget_relearn_net is the signed growing-history cousin, not a first.
- "prequential code length minus final-model code length" as a named quantity: Blier & Ollivier 2018; Finzi et al. 2026 eq. (8) (prior_art.md:14-15, 95).
- Cumulative KL redundancy / log-loss regret: textbook (Cover-Thomas style; source section not verified by me).
- "slow learner collects more" not found in print (prior_art.md:219-222), limited search.
My own web searches (potential-based shaping link, Ng-Harada-Russell 1999; slow-learner critique) FAILED: search tool hit a session limit. UNFETCHED / NOT CHECKED. Potential-based shaping is the obvious folklore home for "reward = difference of a potential telescopes"; nobody in this scoping pass has checked it.
=> No "new theorem", no "first Lean formalisation" claim. Defensible: "elementary accounting identity for Schmidhuber's eq. (5) on a growing history; we did not find it stated".

## Honest-count bucket: GENUINE (as it stands)
- No sorry; all 24 #print axioms = [propext, Classical.choice, Quot.sound] (probes/c04.out, read by me; c04.lean not recompiled by me).
- procrastination's hhelp: not the conclusion, load-bearing (procrastination_needs_hhelp), inhabited (hhelp_witness). Not conditional-form, not vacuous.
- Existentials (sandbagging_unbounded, discount_reverses_procrastination) are explicit witnesses, fine.
- Caveat for the count: ~20 declarations of trivial depth would add ~20 to "genuine" for one telescoping sum. Suggest landing 4-6 named theorems, the rest as lemmas/examples.
Register verdict: the reward definition (principle 3) = compiled as definition; principle 4 "steepness" = repaired/qualified ("needs the discount its sources state"), NOT refuted; S2.1 = neighbour hypothesis, not compiled. Not provenInHouse of any paper sentence.

## Numbers
No empirical numbers. gamma = 1/4, 13/12, 9/4, 5 are witness values, kernel-checked. Measurement discipline n/a.

## Not done by me
c04.lean not recompiled; web prior-art search failed (session limit); telescop hits 9-68 not inspected.
DONE
