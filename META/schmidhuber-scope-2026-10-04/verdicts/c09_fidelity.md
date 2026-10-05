# c09 fidelity / duplication / novelty skeptic (2026-10-04)

Target: META/schmidhuber-scope-2026-10-04/probes/c09.lean (396 lines; theorem list read, kl_direction_trap body read; NOT recompiled by me - recompile is reproduced in verdicts/c09_skeptic.md).

## 1. Fidelity -> ADJACENT (headline framing leans about-the-paper-not-in-it)
Paper sentences (sicejl_48_21.txt):
- S3.5, lines 197-204: "In front of a screen full of white noise ... it will experience highly unpredictable and fundamentally incompressible data. In both cases the data is boring as it does not allow for further compression progress."
- S3.8, lines 213-221: "different subjective observers with different sensory apparati and compressor improvement algorithms will prefer different input sequences. Hence any objective theory of what is good art must take the subjective observer as a parameter".
- S4.3, lines 341-348: "The curiosity reward is again proportional to the predictor's surprise / information gain, this time measured as the Kullback-Leibler distance between the learning predictor's subjective probability distributions before and after new observations - the relative entropy between its prior and posterior."
Findings:
- S3.5's sentence is about COMPRESSION PROGRESS (S2 reward) on "fundamentally incompressible" data. c09 states nothing about compression; it characterises the zero set of the S4.3 KL reward for a one-shot finite Bayes joint. Neighbouring object, not the claim.
- The paper never asserts "boring iff mutual information zero" and never asserts or denies that noise-boredom depends on the model class. It already hedges observer-relatively: S3.6 lines 173-178 ("currently still incompressible ... apparently"), line 262 ("patterns ... that seem arbitrary or random"), and B(D|O,t) carries O. So "turns S3.5 against S3.8" does NOT survive a charitable read as a fault; it is a scope condition the paper's own wording already allows. Present as scope note, never as correction.
- The d2 = reveal observer (one point-mass hypothesis per outcome) has H(obs|hyp)=0: in the learner's own model the observation is NOT noise, it is a deterministic readout of a latent. "Same uniform white noise" holds only for the marginal. The c07 chain rule in the same file says exactly this (noise term 0). Wording must say "same marginal law".
- S4.3 fidelity gap (from lit/formal_framework.md:330-338, source text src_storck_1995_icann.txt:131-139 checked by me): the cited 1995 object is KL between successive ML point estimates of a transition row, truncated (terms with a zero estimate dropped), not KL(posterior||prior) over a hypothesis class. bayesSurprise formalises Itti-Baldi 2005, which S4.3 equates in prose only.
- kl_direction_trap: the paper's phrase indeed fixes no direction (verified in the quote above). New observation (my inference, arithmetic not Lean-checked): the "junk" negative value is not only an in-tree artefact. Storck 1995 variant (3) is KL(new||old) with zero terms dropped; with old=(1,0), new=(1/2,1/2) (second visit yields the other successor) it gives (1/2)ln(1/2) + 0 = -(1/2)ln 2 < 0, the same number as klDivD (uniformDist Bool) (dirac false). So the docstring "the true value is +infinity" is right for mathematics, but the truncated value is what the cited primary's formula returns. Worth one sentence; UNCOMPILED as a statement about Storck.

## 2. Duplicate in tree -> no duplicate of the headline; several parts are one-liners off existing lemmas
Searches (git grep -i over PhysProof/): bayesSurprise, "bayesian surprise", mixJoint, infoGain, "information gain", condSnd, posterior, mutualInfo_eq_zero, "0 < mutualInfo", "mutualInfo.*= 0", Lindley, Itti, "mutualInfo .* = H", independence-iff phrasings. No hit for any posterior/Bayes-surprise object, no positive-mutualInfo witness, no zero-iff.
Existing overlap:
- d1 half of the existential = mutualInfo_prod, JointDistribution.lean:360 (already an `example` at :373 for uniformPair).
- mutualInfo_le_log_card_fst = mutualInfo_le_H_left (JointDistribution.lean:304) + H_le_log_card (ShannonEntropy.lean:199).
- kl_direction_trap conjunct 1 = klDivD_dirac (CrossEntropyKL.lean:353) at q = uniform. "Direction matters" is already klDivD_asymm_witness / klDivD_not_symmetric (CrossEntropyKL.lean:486, :501); the log 0 junk is already documented at CrossEntropyKL.lean:97. New content of the trap: only the explicit NEGATIVE value off full support.
- iff = mutualInfo_eq_klDivD_prod (:244) + nonnegativity; needs the new condSnd/bayesSurprise defs, so not a duplicate.
- Cross-candidate duplication inside the scope: c09 re-proves c07's chain rule (expected_surprisal_eq_infoGain_add_noise) and shares expected_bayesSurprise_eq_mutualInfo with shannon_01/c08 (design/merged.md:805, :819). Must land once in the planned BayesMixture.lean.
- fragmentMutualInfo (QuantumDarwinism/*) is a different (quantum) object; not checked further.

## 3. Mathlib overlap -> content present at measure level, not usable as a one-liner on FinDist
- Mathlib/InformationTheory/KullbackLeibler/Basic.lean:382 klDiv_eq_zero_iff; :68 klDiv_of_not_ac (klDiv = top without absolute continuity - the true value of the trap's second conjunct); ChainRule.lean:204 klDiv_compProd_eq_add.
- grep for mutualInfo in Mathlib/InformationTheory: none. No Bayesian-surprise or mutual-information definition. FinDist/klDivD are in-house real-valued; no bridge to Mathlib klDiv found (not searched exhaustively).

## 4. Prior art -> TEXTBOOK (iff, reveal identity, bound); FOLKLORE/new-packaging for the two-observer framing
- iff: Lindley 1956 Theorem 1, "I(E) >= 0, with equality if, and only if, p(x|theta) does not depend on theta" (quoted in lit/prior_art.md:141, fetched by the lit agent via OCR; not re-fetched by me). Also I(X;Y)=0 iff independent (Cover-Thomas; unfetched, from memory). The pointwise "every a" form follows from nonnegativity; no named source for it.
- mutualInfo_reveal: I(X;X) = H(X), textbook self-information (Cover-Thomas; unfetched).
- Noise-insensitivity of the KL reward vs surprisal: Orseau-Lattimore-Hutter 2013 Prop. 9 (lit/prior_art.md:103-121, fetched there). c09's twist (a memorising class makes the KL reward positive on a uniform marginal) is the standard caveat that information gain is relative to the class; I found no source stating it in this two-observer form; not searched on the web.
- Itti-Baldi 2009 Table 1 (snow: high Shannon rate, low surprise; lit/empirical.md:158) is the empirical neighbour; not used in the statement.

## 5. Bucket / register
- Honest-count: GENUINE (kernel-pure, no hypotheses repackaged, existentials inhabited by constructions). Caveats: noise_boredom_is_model_relative (non-strict) is uninformative at card 1 (prober proved no_separation_at_card_one) - lead with _strict / _pointwise; kl_direction_trap conjunct 2 is a fact about a totalisation convention; the names "noise_*" assert a property the statements do not carry (noiseOrBias.fst is (5/8,3/8), not uniform: noiseOrBias_fst_ne_uniform) - rename or it is a name-asserts-a-property defect.
- Register: scopeBoundary for S3.5 (as design/merged.md:794 already has it), NOT "provenInHouse" for S3.8 (merged.md:798 lists c09 there; the S3.8 sentence is about art preference under compressors, c09 supports it only by analogy) and NOT "wording corrected" for S4.3 without the Storck caveat above. Label: formalisation of Lindley Thm 1 + two witnesses.
- Novelty grade: textbook (new-packaging at most for the paired witness).

## 6. Numbers
- 1/4, 1/4, 3/8, 1/8; log 2; log |X|; 0: mathematical constants chosen by the construction, kernel-checked; no empirical quantity, Measurement discipline not applicable. Marginals (5/8, 3/8) and (1/2, 1/2) match noiseOrBias_fst / _snd as reported; not re-derived by me beyond 1/4+3/8 = 5/8.
- Storck -(1/2) ln 2: my hand arithmetic from the fetched formula; unverified in Lean.
- No paper numeral is used. Nothing contradicted.

DONE
