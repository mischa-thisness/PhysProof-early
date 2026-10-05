# c08 fidelity / duplication / novelty checkpoint (2026-10-04)

## Fidelity: ADJACENT (not faithful)
- S2.1 (paper txt lines 121-126): "An inherent assumption of this approach is that in realistic worlds a better explanation of the past can only help to better predict the future, and to accelerate the search for solutions to externally given tasks, ignoring the possibility that curiosity may actually be harmful and "kill the cat.""
- S4.3 (txt lines 341-348): "The curiosity reward is again proportional to the predictor's surprise / information gain, this time measured as the Kullback-Leibler distance between the learning predictor's subjective probability distributions before and after new observations - the relative entropy between its prior and posterior."
- S6 (txt lines 445-448): "Does the intrinsic reward indeed vanish as the predictions become perfect or do not improve any more?"
- Gaps between sentence and theorem:
  1. Paper DECLARES an assumption about "realistic worlds" and an arbitrary adaptive compressor; it asserts no theorem. c08 proves an expectation statement under the learner's OWN mixture for an exact Bayesian. "can only help" reads pointwise; c08 gives only the mean, and its own witness shows pointwise path-dependence. So "the paper's assumption is a theorem" overclaims; correct wording: "for a well-specified Bayesian the first half holds in expectation".
  2. Second half of the sentence (external tasks; curiosity harmful) untouched.
  3. S4.3's cited 1995 work (Storck et al.) uses KL between ML point estimates of transition probabilities, truncated at zeros, NOT a Bayesian posterior over models (lit/formal_framework.md, Source 3, lines 326-338). c08's bayesUpdate is the Itti-Baldi / Lindley object. The paper's own prose says "prior and posterior", so c08 matches the paper's words but not the cited implementation.
  4. S6 question 2 is an empirical question to human subjects; totalGain_le_prior_entropy gives a finite budget (hence vanishing in sum, in expectation), an adjacent mathematical analogue, not an answer.
- No fault in the paper is claimed by c08; the paper flags its own assumption honestly. Nothing to "correct".

## Duplicate in tree: none found
- git grep -i over PhysProof/ for: bayesUpdate, posterior, mixJoint, predictive, infoGain, "information gain", "bayesian surprise", data.processing/dataProcessing, condMutual, chain rule/chainRule, kl_chain, curiosity, "compression progress", Lindley.
- Hits are unrelated: posterior only as fMRI numerals (Foundations/Cognition/CommonModel.lean:382,619); data processing only in quantum docstrings (Foundations/QuantumDarwinism/SpectrumBroadcast.lean:148,241,361,403; DensityOperator.lean:1190).
- Building blocks present and reused, not duplicated: mutualInfo (JointDistribution.lean:215), mutualInfo_eq_klDivD_prod (:244), mutualInfo_nonneg (:270), mutualInfo_le_H_left (:304), klDivD (CrossEntropyKL.lean:125), klDivD_self (:242), klDivD_pos (:289), crossEntropy_self' (:303).
- Slate-internal overlap: c08 re-declares c07's Bayesian layer (mixJoint, evidence, bayesUpdate). Must be deduplicated at landing.

## Mathlib overlap: partial, different type universe
- Mathlib/InformationTheory/KullbackLeibler/ChainRule.lean:204 klDiv_compProd_eq_add: klDiv (mu (x) kappa) (nu (x) eta) = klDiv mu nu + klDiv (mu (x) kappa) (mu (x) eta). Measure-level, ENNReal-valued. expected_klPostTo_split is this chain rule applied to the swapped joint (posterior disintegration); :182 klDiv_compProd_left also relevant.
- Mathlib/Probability/Kernel/Posterior.lean:69 posterior (kappa-dagger-mu), :293 posterior_eq_withDensity_of_countable. Bayesian posterior exists in Mathlib.
- No mutual information in Mathlib (grep -rli "mutualInfo|mutual information" over Mathlib: zero files). No data-processing inequality for MI found.
- Not a one-liner: in-house FinDist / klDivD is real-valued with log(x/0)=0 convention; a bridge FinDist -> Measure does not exist in tree (not checked exhaustively). Per charter in-house is fine, but disclose that the additivity theorem is Mathlib's KL chain rule in finite real-valued dress.

## Prior art: textbook / known; new packaging only
- I(X;Theta) = E KL(post||prior), additivity in expectation: Lindley 1956 Def. 2, Thm 1-2 (FETCHED by lit agent, OCR; lit/prior_art.md:138-145). Sun, Gomez, Schmidhuber 2011 eq. (2) "the information gain is additive in expectation" and "they are additive only in expectation" (FETCHED by lit agent, arXiv:1103.5708v1; lit/prior_art.md:57-64). I did not re-fetch either.
- I(X;X') <= I(X;Theta): data-processing inequality for the Markov chain X - Theta - X' (Cover-Thomas Thm 2.8.1; edition/page unfetched, from memory).
- I <= H(Theta) for finite Theta: standard; no first source verified (lit/prior_art.md:144).
- Pointwise non-additivity: stated in Sun et al. 2011 itself, so not even folklore-only; it is in print from Schmidhuber's group.
- Grade: textbook. Nothing plausibly new. Value = first in-tree Bayesian layer + compiled S2.1/S4.3 reading.

## Honest-count bucket: genuine
- c08.out: nine theorems, axioms [propext, Classical.choice, Quot.sound] only; no sorry (probe report; .out file read by me, exit status not re-run).
- Not conditional-form: only hypothesis is hac (absolute continuity), satisfiable at v = w, and it is not the conclusion. Not vacuous: main chain has no hypotheses.
- Witness-depth caveat: zero-evidence dite defaults and log 0 = 0 conventions; n-step is a recursive expectation, not I(history;Theta).
- Register verdict: provenInHouse for a claim worded "for an exact Bayesian, expected predictive saving is >= 0 and expected total surprise <= H(prior)". For the paper's S2.1 sentence as written the fitting verdict is NOT provenInHouse: the general-compressor / realistic-world / external-task assumption stays an assumption (permanentGap or notFinitelyTestable by the index idiom; register idiom not re-read by me).

## Numbers
- No empirical number in the statement. 1/2, 3/4, 1/4, 3/8 are witness data chosen by the designer and kernel-checked (c08.lean:302-342); not from the paper. Measurement discipline: not applicable.

DONE
