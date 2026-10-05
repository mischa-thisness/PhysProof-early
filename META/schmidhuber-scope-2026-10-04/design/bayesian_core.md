# Design slate: lens "bayesian_core" (Shannon / Bayesian core over FinDist)

Scoping pass 2026-10-04, read-only. Designer checkpoint file; candidates are appended as they are finished.
All in-tree paths relative to /home/mischa/projects/PhysProof/. Probe files live in
META/schmidhuber-scope-2026-10-04/probes/design_bayesian_core_*.lean.

Status words: COMPILED = the statement and a full proof passed `lake env lean` with no error lines in this pass;
ELABORATED = statement checked with `sorry`-free proof absent (not used unless said); UNCOMPILED = written by hand only.

## Working notes (before candidates)

- Reading of the three S4 signals on one finite Bayes mixture (prior `w : FinDist Θ`, likelihood `K : Θ → FinDist X`,
  evidence `ξ x = ∑ θ, w θ * K θ x`):
  S4.1 = surprisal `-log ξ x`; S4.3 = information gain `KL(posterior ‖ prior)`;
  principle 3 / eq. (5) restricted to the newest datum = prediction gain `log ξ'(x) - log ξ(x)` where `ξ'` is the
  evidence under the posterior (old vs new predictor tested on the same datum).
- In-tree gaps this lens must fill first: a channel-induced joint (shannon map G2), a Bayes update (G1), the
  chain rule for a channel joint (G3), an empirical distribution of a finite data string (G5).

## Compile log

- probes/design_bayesian_core_01_mixture.lean — COMPILED 2026-10-04 (about 1.4 s, no error lines; one `push_neg` deprecation
  warning). `#print axioms` = [propext, Classical.choice, Quot.sound] for `reward_ladder`,
  `predictionGain_eq_infoGain_add_kl`, `expected_surprisal_eq_infoGain_add_noise`, `noise_separation`.
  Imports only PhysProof.Foundations.InformationTheory.JointDistribution.
- probes/design_bayesian_core_02_witnesses.lean — COMPILED (first run had one real error, an extra `norm_num` after the goal
  closed; that also serves as evidence the checker was live). Axioms as above for `noise_boredom_is_model_relative`,
  `surprisal_and_infoGain_rank_oppositely`, `infoGain_eq_surprisal_iff`, `mutualInfo_reveal`.

---

## C1. `reward_ladder` (+ `predictionGain_eq_infoGain_add_kl`, `noise_separation`)  — COMPILED

- paper_section: S4.1, S4.2, S4.3 (and S2 principle 3).
- claim_compiled: S4.2 "one should not focus on the errors of the predictor, but on its improvements"; S4.3 "The curiosity
  reward is again proportional to the predictor's surprise / information gain, this time measured as the Kullback-Leibler
  distance between the learning predictor's subjective probability distributions before and after new observations".
- informal: on ONE finite Bayes mixture and ONE observation x with positive evidence, the three reward signals are totally
  ordered: 0 ≤ KL(posterior‖prior) ≤ log ξ'(x) − log ξ(x) ≤ −log ξ(x), and the middle gap is exactly
  KL(posterior ‖ twice-updated posterior). If the likelihood does not depend on the hypothesis the first two are 0 while
  the third is −log k(x).
- new defs (5): `FinDist.mixJoint`, `evidence`, `bayesUpdate`, `infoGain`, `predictionGain`, `surprisal` (6 with the joint).
- lean (compiled):
    theorem predictionGain_eq_infoGain_add_kl (w : FinDist Θ) (K : Θ → FinDist X) (x : X) (h : 0 < evidence w K x) :
      predictionGain w K x h = infoGain w K x h
        + klDivD (bayesUpdate w K x h) (bayesUpdate (bayesUpdate w K x h) K x (evidence_bayesUpdate_pos w K x h))
    theorem reward_ladder (w : FinDist Θ) (K : Θ → FinDist X) (x : X) (h : 0 < evidence w K x) :
      0 ≤ infoGain w K x h ∧ infoGain w K x h ≤ predictionGain w K x h ∧ predictionGain w K x h ≤ surprisal w K x
    theorem noise_separation (w : FinDist Θ) (k : FinDist X) (x : X) (h : 0 < evidence w (fun _ => k) x) :
      infoGain w (fun _ => k) x h = 0 ∧ predictionGain w (fun _ => k) x h = 0 ∧ surprisal w (fun _ => k) x = - Real.log (k.prob x)
- proof route: `klDivD_nonneg_of_absolutelyContinuous` (JointDistribution.lean:224) twice; termwise log algebra with a
  zero-mass case split; `Real.log_nonpos`; `klDivD_self` (CrossEntropyKL.lean:242).
- kind: genuine-theorem. est_loc: 230 as compiled (definitions + lemmas + three theorems).
- self_check:
  - vacuity: hypothesis `0 < evidence w K x` holds for some x for every (w, K) because evidence sums to 1; hand witness with
    all three inequalities STRICT: w uniform on Fin 2, K 0 = (1/4,3/4), K 1 = (3/4,1/4), x = 0 gives
    IG = (3/4)log 3 − log 2 ≈ 0.131, PG = log(5/4) ≈ 0.223, surprisal = log 2 ≈ 0.693 (hand arithmetic, UNCOMPILED).
  - circularity: none; the gap identity is derived, the ordering follows from two Gibbs applications.
  - conditional-form: no; the only hypothesis is positivity of evidence, needed for the posterior to exist.
  - hidden constraints: nats (Real.log); zero-mass hypotheses handled by absolute continuity, no full-support assumption;
    Θ and X nonempty automatically (a FinDist exists).
  - counterexample search: tried K θ x = 0 for some θ (posterior zero there: both sides of the gap identity drop the term),
    and the point-mass world (IG = PG = surprisal, ladder collapses to equalities). No counterexample.
- novelty: formalisation of a known theorem. IG ≤ PG and PG = IG + KL(w'‖w'') are Bellemare et al. 2016
  (arXiv:1606.01868, Theorem 1 / Lemma 1, digest item); the upper end PG ≤ surprisal and the noise corollary are one line
  each. New packaging: all three S4 signals in one chain.
- risk: `predictionGain` is the single-datum variant; it equals the paper's eq.-(5) reward only when X is read as the whole
  history and code length is −log mixture probability (a one-part code that does not charge for the weights). Presenting
  it as "Schmidhuber's reward" without that sentence would overclaim.

## C2. `expected_surprisal_eq_infoGain_add_noise` (+ `infoGain_eq_surprisal_iff`, `noise_world_rewards`) — COMPILED

- paper_section: S3.5, S4.1 vs S4.3.
- claim_compiled: S3.5 "In front of a screen full of white noise conveying a lot of information and 'novelty' and
  'surprise' in the traditional sense of Boltzmann and Shannon, however, it will experience highly unpredictable and
  fundamentally incompressible data"; S4.2 "the system will concentrate its search on those parts of the environment
  where it can always get high prediction errors due to noise or randomness".
- informal: expected S4.1 reward = expected S4.3 reward + prior-weighted entropy of the likelihoods:
  H(X) = I(X;Θ) + Σ_θ w(θ) H(K θ). The two rewards agree iff every hypothesis with prior weight predicts with zero entropy.
- lean (compiled):
    theorem H_mixJoint (w : FinDist Θ) (K : Θ → FinDist X) : H (FinDist.mixJoint w K) = H w + ∑ θ, w.prob θ * H (K θ)
    theorem expected_surprisal_eq_infoGain_add_noise (w : FinDist Θ) (K : Θ → FinDist X) :
      H (FinDist.mixJoint w K).fst = mutualInfo (FinDist.mixJoint w K) + ∑ θ, w.prob θ * H (K θ)
    theorem infoGain_eq_surprisal_iff (w : FinDist Θ) (K : Θ → FinDist X) :
      mutualInfo (FinDist.mixJoint w K) = H (FinDist.mixJoint w K).fst ↔ ∀ θ, 0 < w.prob θ → H (K θ) = 0
- proof route: `Real.negMulLog_mul` (Mathlib), `Fintype.sum_prod_type_right`, definition of `mutualInfo`
  (JointDistribution.lean:215), `Finset.sum_eq_zero_iff_of_nonneg`, `H_nonneg` (ShannonEntropy.lean:170).
- kind: genuine-theorem (the chain rule for a channel joint, absent in-tree per shannon map G3). est_loc: 70.
- self_check: vacuity none (no hypotheses on the identity); circularity none; not conditional-form; hidden constraints:
  `mutualInfo` is a definition H fst + H snd − H joint, so the identity is the chain rule H(X,Θ)=H(Θ)+H(X|Θ) in disguise,
  which is what `H_mixJoint` proves by computation; counterexample search: noise world gives 0 + H k, reveal world gives
  H p + 0, both compiled.
- novelty: textbook (chain rule). The reading "prediction-error reward = information gain + a noise term the learner can
  never remove" is the standard epistemic/aleatoric split; Orseau-Lattimore-Hutter 2013 (digest) state the deterministic
  coincidence for their agents.
- risk: it is a statement about the agent's OWN joint (shannon map trap T9). If the world's law differs from the mixture
  the left side is not the realised mean surprisal.

## C3. `noise_boredom_is_model_relative` — COMPILED (counter-model)

- paper_section: S3.5 read against S3.8-3.10.
- claim_compiled: S3.5 "In both cases the data is boring as it does not allow for further compression progress"; S3.8
  "any objective theory of what is good art must take the subjective observer as a parameter".
- informal: two Bayesian observers whose observation law is the same uniform white noise have expected Bayesian surprise 0
  and log n respectively. "White noise is boring" is not a property of the data law; it is a property of (data, model class).
- lean (compiled):
    theorem noise_boredom_is_model_relative (X : Type) [Fintype X] [Nonempty X] [DecidableEq X] :
      ∃ d₁ d₂ : FinDist (X × X), d₁.fst = uniformDist X ∧ d₂.fst = uniformDist X ∧
        mutualInfo d₁ = 0 ∧ mutualInfo d₂ = Real.log (Fintype.card X)
  with new def `FinDist.reveal p := FinDist.mixJoint p (fun θ => dirac θ)` and `mutualInfo_reveal : mutualInfo p.reveal = H p`.
- proof route: `mutualInfo_prod` (JointDistribution.lean:360), C2, `H_dirac` (ShannonEntropy.lean:244),
  `H_uniform_eq_log_card` (:184).
- kind: counter-model. est_loc: 40 on top of C2.
- self_check: vacuity: instantiable at X = Fin 2 (then the two values are 0 and log 2 > 0; for card X = 1 both are 0, so the
  separation needs 2 ≤ card X, which should be added as a strict corollary); circularity none; not conditional;
  hidden constraint: `Type` not `Type*` only to keep the existential simple; degenerate-model check done (card 1).
- novelty: folklore (aleatoric vs epistemic is model-relative); new packaging as a caveat on S3.5. Also supplies the first
  strictly positive `mutualInfo` witness the tree lacks (shannon map trap 11).
- risk: a reader may object that the second observer's hypothesis class (one point-mass hypothesis per outcome) is
  "memorisation". That is the point: the budget theorem (C7/C8) then charges it H(prior) = log n. It must be presented
  together with the budget, otherwise it reads as a refutation of the paper rather than a scope condition.

## C4. `surprisal_and_infoGain_rank_oppositely` — COMPILED (counter-model)

- paper_section: S2 principle 4, S3.6, S4.1 vs S4.3.
- claim_compiled: principle 4 "maximize expected reward, including intrinsic curiosity reward"; S4.2 "Otherwise the system
  will concentrate its search on those parts of the environment where it can always get high prediction errors due to
  noise or randomness".
- informal: with prior (1/4,3/4) on a binary hypothesis, experiment A (a fair coin independent of the hypothesis) has higher
  expected surprisal than experiment B (read the hypothesis), while B has strictly higher expected information gain (A has 0).
  So an S4.1-maximiser picks the coin and an S4.3-maximiser does not.
- lean (compiled):
    theorem surprisal_and_infoGain_rank_oppositely :
      ∃ dA dB : FinDist (Fin 2 × Fin 2), dA.snd = skewCoin ∧ dB.snd = skewCoin ∧
        H dB.fst < H dA.fst ∧ mutualInfo dA < mutualInfo dB
- proof route: `gibbs_strict` (CrossEntropyKL.lean:319), `crossEntropy_skew_flat` (:399), `klDivD_skew_flat` (:451),
  `klDivD_eq_crossEntropy_sub_H` (:297), C2/C3 lemmas.
- kind: counter-model. est_loc: 45.
- self_check: vacuity n/a (closed existential with both priors pinned to the same `skewCoin`, so the two experiments are
  comparable); the existential is not degenerate: the conjuncts force dA ≠ dB and a strict order both ways;
  hidden constraint: exact arithmetic reduces to 3 < 4 and 27 < 256.
- novelty: known (Orseau, Lattimore, Hutter 2013: Shannon-KSA "prefers to observe coin flips"; digest). This is a two-line
  finite witness of it, not a theorem about their agents.
- risk: it compares two one-shot experiments; it says nothing about a sequential RL policy (the tree has no policy object).

## Compile log (continued)

- probes/design_bayesian_core_03_prequential.lean (598 lines) — COMPILED, exit 0, 0 error lines, no sorryAx; 15 names printed,
  all [propext, Classical.choice, Quot.sound]. Extra import: Mathlib.Analysis.Convex.SpecificFunctions.Basic (for
  `strictConcaveOn_log_Ioi`; not in JointDistribution's closure — a landing module must import it).
- Liveness control: a planted mutant of `stepReward_eq_crossEntropy_drop` (factor t+2 instead of t+1) FAILED with 3 errors
  (scratchpad bc/mutant_03.lean). A failed proof is a liveness control, not a refutation of the mutant.
- probes/design_bayesian_core_04_additivity.lean (160) — COMPILED after one real fix (a `rw` pattern), axioms as above.
- probes/design_bayesian_core_05_predictive.lean (237) — COMPILED first run, axioms as above.
- probes/design_bayesian_core_06_parts.lean (32) — COMPILED.
- Numeric counterexample search with TRUE conventions (KL = +inf off support), scratchpad bc/check.py, seed 20261004:
  4000 random mixtures with zeros + 1500 random data strings. Max residuals 1e-14 or below on every identity
  (C1 gap, C2 chain, C5 step, C6 total, C7 ledger, C8 split, C9 gap); 0 violations of every inequality.

---

## C5. `stepReward_eq_kl_drop` (+ `stepReward_ml`, `reward_not_monotone_in_improvement`) — COMPILED

- paper_section: S2 principle 3, S4.3, S5 (first paragraph), S6 question 1.
- claim_compiled: S5 "interestingness is a measure of learning progress, for example, based on the relative entropy between
  prior and posterior (Section 4.3), or the saved number of bits needed to encode the data (Section 1), or something
  similar"; S6 "Is the reward indeed strongest when the predictions are improving most rapidly?"
- informal: for a learner holding per-symbol models q_t on a data string, the eq.-(5) reward at step t+1 (old vs new model on
  the same history) is exactly (t+1) x [KL(p̂ ‖ q_t) − KL(p̂ ‖ q_{t+1})], p̂ the empirical law of the history. For the
  maximum-likelihood learner it is (t+1)·KL(p̂_{t+1} ‖ q_t) ≥ 0: the 1995 KL reward times the history length. Hence the two
  measures the paper lists as interchangeable differ by the factor "length of the stored history", and a smaller
  improvement late can out-earn a larger improvement early (explicit witness).
- new defs: `symCount`, `empirical`, `codeLen`, `stepReward`; lemma `staticLoss_eq` (method of types),
  `crossEntropy_eq_H_add_kl_of_ac` (Gibbs split under absolute continuity; in-tree form needs full support,
  CrossEntropyKL.lean:186).
- lean (compiled):
    theorem stepReward_eq_kl_drop (q : ℕ → FinDist α) (x : ℕ → α) (t : ℕ)
        (h0 : ∀ i, 0 < (q t).prob i) (h1 : ∀ i, 0 < (q (t + 1)).prob i) :
      stepReward q x t = (t + 1 : ℝ) * (klDivD (empirical x (t + 1) t.succ_pos) (q t)
                                         - klDivD (empirical x (t + 1) t.succ_pos) (q (t + 1)))
    theorem stepReward_ml (q : ℕ → FinDist α) (x : ℕ → α) (t : ℕ)
        (hml : q (t + 1) = empirical x (t + 1) t.succ_pos)
        (hac : ∀ i, (q t).prob i = 0 → (empirical x (t + 1) t.succ_pos).prob i = 0) :
      stepReward q x t = (t + 1 : ℝ) * klDivD (empirical x (t + 1) t.succ_pos) (q t) ∧ 0 ≤ stepReward q x t
    theorem reward_not_monotone_in_improvement :
      (Real.log ((lateLearner 10).prob 0) - Real.log ((lateLearner 9).prob 0)
          < Real.log ((lateLearner 1).prob 0) - Real.log ((lateLearner 0).prob 0)) ∧
      stepReward lateLearner (fun _ => (0 : Fin 2)) 0 < stepReward lateLearner (fun _ => (0 : Fin 2)) 9
- proof route: `Finset.sum_fiberwise_of_maps_to`, `Finset.card_eq_sum_card_fiberwise` (Mathlib);
  `crossEntropy_eq_H_add_kl` (CrossEntropyKL.lean:186), `crossEntropy_self'` (:303),
  `klDivD_nonneg_of_absolutelyContinuous` (JointDistribution.lean:224).
- kind: genuine-theorem (+ one counter-model). est_loc: 190.
- self_check:
  - vacuity: `hac` of `stepReward_ml` holds exactly when the newest symbol was seen before under q_t = p̂_t; e.g. data 0,1,0
    at t = 2 (p̂_2 = (1/2,1/2), p̂_3 = (2/3,1/3)). At a first-seen symbol `hac` fails and so does the equation
    (hand check: the cross-entropy junk gives 0 where H + KL gives −p̂ log p̂), so the hypothesis is load-bearing.
  - circularity / conditional-form: none.
  - hidden constraints: nats; `empirical` needs 0 < n and DecidableEq; `infoContent q a = −log 0 = 0` when a model calls an
    observed symbol impossible (shannon map trap T2), so `stepReward_eq_crossEntropy_drop` (no support hypothesis) is a true
    identity in junk arithmetic but only meaningful when every model gives the observed symbols positive mass.
  - counterexample search: numeric (1500 strings, residual 1.4e-14); planted mutant fails.
- novelty: the core is the textbook method-of-types identity. Packaging is new relative to the digest: it derives the link
  the paper only asserts (lit/formal_framework: "The link from KL / Huffman coding to 'saved bits' is asserted, not
  derived") and exposes the history-length factor. Observation by inspection, uncompiled: the in-tree `klDivD` junk
  convention (terms with a zero denominator contribute 0) coincides with the truncation Storck et al. 1995 define
  ("d_k(t) = 0 if p*(t+1) = 0 or p*(t) = 0", as quoted in the digest).
- risk: model class is per-symbol (i.i.d.) codes; with a different class (Markov, sequence models) "empirical law" must be
  replaced by the class's sufficient statistic. The S6 counter-model is about eq. (5), not about human reward.

## C6. `total_reward_eq_static_regret_iff` (+ `total_reward_eq`, `total_reward_le_static_regret`,
##     `total_reward_sub_of_same_final`, `stepReward_of_no_update`) — COMPILED

- paper_section: S2 principle 3, S3.13, S6 question 2.
- claim_compiled: principle 3 "whenever it learns to reduce the number of bits required to encode the historic data, generate
  an intrinsic reward signal or curiosity reward signal in proportion to the compression progress, that is, the number of
  saved bits"; S6 "Does the intrinsic reward indeed vanish as the predictions become perfect or do not improve any more?"
- informal: cumulative reward = online log-loss − final model's log-loss on the same data ≤ online log-loss − n·H(p̂_n),
  the regret against the best static code in hindsight, with equality iff the final model is the empirical law. Two
  learners that end at the same model on the same data differ in total reward by exactly their difference in online
  loss: the worse online predictor earns more. A learner that never changes earns 0 whatever its error.
- lean (compiled):
    theorem total_reward_eq (q : ℕ → FinDist α) (x : ℕ → α) (n : ℕ) :
      ∑ t ∈ range n, stepReward q x t = ∑ t ∈ range n, infoContent (q t) (x t) - codeLen q x n n
    theorem total_reward_eq_static_regret_iff (q : ℕ → FinDist α) (x : ℕ → α) (n : ℕ) (hn : 0 < n)
        (hfull : ∀ i, 0 < (q n).prob i) :
      ∑ t ∈ range n, stepReward q x t = ∑ t ∈ range n, infoContent (q t) (x t) - n * H (empirical x n hn)
        ↔ empirical x n hn = q n
    theorem total_reward_sub_of_same_final (q q' : ℕ → FinDist α) (x : ℕ → α) (n : ℕ) (hfinal : q n = q' n) :
      ∑ t ∈ range n, stepReward q x t - ∑ t ∈ range n, stepReward q' x t
        = ∑ t ∈ range n, infoContent (q t) (x t) - ∑ t ∈ range n, infoContent (q' t) (x t)
- proof route: induction (the instrument_00 identity instantiated; C 0 0 = 0), `gibbs_inequality` (CrossEntropyKL.lean:204),
  `crossEntropy_eq_H_iff` (:309), C5's `staticLoss_eq`.
- kind: genuine-theorem. est_loc: 110.
- self_check:
  - vacuity: hfull instantiable (any smoothed learner). `hfinal` instantiable non-trivially: q = "hold r until step n then
    jump to m", q' = any other path ending at m.
  - conditional-form: no. `total_reward_sub_of_same_final` is a two-line corollary of the identity; it must be shipped as a
    corollary, not as a headline.
  - hidden constraints: undiscounted sum (discounting pulls the other way; say so in the docstring); junk `infoContent`
    at zero-mass symbols as in C5; ℝ-valued, no Nat subtraction.
  - degenerate model: constant learner gives 0 = online − final with online = final; n = 0 gives 0 = 0.
  - counterexample search: numeric, 0 violations; equality case checked by the iff.
- novelty: per lit/prior_art the growing-history identity "was not found stated in print" (nearest: Finzi et al. 2026 eq. 8;
  Blier-Ollivier 2018) and the slow-learner corollary "not found in print"; both are elementary. Mittal-Gupta 2026 already
  mechanise the FIXED-data telescoping in Lean 4, so no "first Lean formalisation of compression progress" claim.
  The regret reading with its equality case is new packaging. I searched nothing myself; absence is the digest's.
- risk: the identity is exact only for additive log-loss codes with per-symbol models; for Schmidhuber's C_l = l(p) it is a
  different object. And "slow learner earns more" is an accounting fact about an undiscounted total with a fixed endpoint,
  not a claim that Schmidhuber's agent can choose to learn slowly.

## C7. `bayes_total_reward_ledger` (+ `netInfoGain_le_total_reward`, `bayes_lifetime_curiosity_le`,
##     `bayes_lifetime_curiosity_le_of_type`, `klDivD_mixture_le`, `mixture_pointwise_regret`) — COMPILED

- paper_section: S3.5, S3.13, S4.3, S6 question 2 (and S1 "simplest explanation").
- claim_compiled: S3.13 "Once a joke is known, however, it is not funny any more, because additional compression progress is
  impossible"; S3.5 "In both cases the data is boring as it does not allow for further compression progress".
- informal: for the Bayes plug-in learner over a finite class of i.i.d. models, on EVERY data string and every full-support
  hypothesis θ with prior weight: cumulative eq.-(5) reward = log(posterior weight of θ / prior weight of θ)
  + (log-loss of θ − log-loss of the final predictive). Consequences, both compiled:
  KL(posterior_n ‖ prior) ≤ cumulative reward ≤ log(1/w θ) + n·KL(p̂_n ‖ k_θ).
  If the data's empirical law is one of the hypotheses the lifetime reward is at most that hypothesis's prior surprisal,
  whatever its entropy: under this reading noise is boring exactly to the extent the prior already expected noise.
- new defs: `mixture`, `lik`, `seqEvidence`, `bayesPred`, `bayesLearner`, `postWeight`, `seqPosterior`.
- lean (compiled):
    theorem bayes_total_reward_ledger (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (θ : Θ)
        (hw : 0 < w.prob θ) (hk : ∀ a, 0 < (k θ).prob a) (n : ℕ) :
      ∑ t ∈ range n, stepReward (bayesLearner w k x θ hw hk) x t
        = (Real.log (postWeight w k x θ n) - Real.log (w.prob θ))
          + (∑ i ∈ range n, infoContent (k θ) (x i) - codeLen (bayesLearner w k x θ hw hk) x n n)
    theorem netInfoGain_le_total_reward (... same binders ...) (hall : ∀ θ' a, 0 < (k θ').prob a) :
      klDivD (seqPosterior w k x n (seqEvidence_pos w k x θ n hw hk)) w
        ≤ ∑ t ∈ range n, stepReward (bayesLearner w k x θ hw hk) x t
    theorem bayes_lifetime_curiosity_le (... same binders ...) (n : ℕ) (hn : 0 < n) :
      ∑ t ∈ range n, stepReward (bayesLearner w k x θ hw hk) x t
        ≤ - Real.log (w.prob θ) + n * klDivD (empirical x n hn) (k θ)
    theorem klDivD_mixture_le (w : FinDist Θ) (K : Θ → FinDist X) (θ : Θ) (hw : 0 < w.prob θ) :
      klDivD (K θ) (mixture w K) ≤ - Real.log (w.prob θ)
- proof route: C6 identity; telescoping of log-evidence (`Finset.prod_range_succ`, `Real.log_prod`); dominance by
  `Finset.single_le_sum`; Jensen via `strictConcaveOn_log_Ioi.concaveOn.le_map_sum` (Mathlib); `gibbs_inequality`.
- kind: genuine-theorem. est_loc: 300.
- self_check:
  - vacuity: hw/hk instantiable (put the uniform hypothesis in the class). `hall` is stronger than needed (only hypotheses
    with posterior weight need positive likelihood) but instantiable.
  - circularity: none; the ledger is derived from the C6 identity and the evidence telescope.
  - conditional-form: `total_reward_le_cost_add_misfit` takes an online-loss bound as hypothesis; it is DISCHARGED for the
    Bayes learner by `online_loss_bayesLearner_le`, so the shipped theorem has no such hypothesis.
  - hidden constraints: the learner is the PLUG-IN reading (model at step s = posterior-predictive next-symbol law, used as a
    static code for the whole history). The other natural reading, re-scoring the history with the posterior-weighted
    mixture, is a different C s t and is not covered. `bayesLearner` takes θ only to prove totality; by proof irrelevance
    the learner does not depend on it.
  - degenerate model: one hypothesis ⇒ learner constant, total 0, ledger reads 0 = 0 + 0, upper bound n·KL ≥ 0.
  - counterexample search: numeric, 1500 strings, 0 violations of both bounds, ledger residual 8e-15; the total was never
    negative, as the lower bound predicts.
- novelty: `klDivD_mixture_le` is the finite one-shot form of the dominance/regret bound (Solomonoff 1978; Hutter 2007 eq. 5,
  digest) and is the first non-repackaged dominance statement in the tree (`solomonoff_dominance`,
  AlgorithmicProbability.lean:522, is a structure field by its own docstring :513-519). The lower bound is the cumulative
  analogue of Bellemare et al. 2016 IG ≤ PG. The ledger identity and the two-sided sandwich on Schmidhuber's cumulative
  reward are not in the digest: new packaging, plausibly new as a stated identity; not searched by me.
- NOT proved, do not claim: that the total CONVERGES to log(1/w θ) when the posterior concentrates (hand example
  Θ = {(1/2,1/2),(1/4,3/4)}, all-ones data: limit log 2; uncompiled); any expectation over data; anything for a
  continuous parameter (Lindley's Gaussian example grows without limit, digest).
- risk: the misfit term n·KL(p̂_n ‖ k_θ) is linear in n when no hypothesis matches the data's type, so "finite budget" is a
  statement about data whose type is (near) the class, not about all data.

## C8. `expected_klPostTo_split` (+ `infoGain_not_additive_pointwise`) — COMPILED; n-step budget UNCOMPILED

- paper_section: S4.2 ("tried to maximize information gain"), S4.3, S6 question 2.
- claim_compiled: S4.3 "the relative entropy between its prior and posterior".
- informal: from any current belief w and any reference belief v with w ≪ v (e.g. the original prior),
  E_x[KL(post_x ‖ v)] = E_x[KL(post_x ‖ w)] + KL(w ‖ v): step-wise Bayesian surprise adds up to the net information gain IN
  EXPECTATION. Pointwise it does not: beliefs (1/2,1/2) → (3/4,1/4) → (1/2,1/2) have net gain 0 and two strictly positive
  step gains. With the compiled shannon-probe bound `expected_bayesSurprise_le_prior_entropy` the expected lifetime
  S4.3 reward over a finite hypothesis class is at most H(prior).
- lean (compiled):
    theorem expected_klPostTo_split (w v : FinDist Θ) (K : Θ → FinDist X) (hac : ∀ θ, v.prob θ = 0 → w.prob θ = 0) :
      ∑ x, evidence w K x * klPostTo w v K x = ∑ x, evidence w K x * klPostTo w w K x + klDivD w v
    theorem infoGain_not_additive_pointwise :
      klDivD (bayesUpdate leanZero swingK 1 swing_ev1_pos) halfHalf = 0 ∧
      0 < klDivD (bayesUpdate halfHalf swingK 0 swing_ev0_pos) halfHalf ∧
      0 < klDivD (bayesUpdate leanZero swingK 1 swing_ev1_pos) leanZero
  UNCOMPILED n-step form (needs an expectation over length-n histories under the mixture; est. 150-250 lines):
    ∑ over steps of expected step-wise KL = mutualInfo (joint of (history, Θ)) ≤ H w.
- proof route: termwise `Real.log_div` with a zero-evidence case split; `Finset.sum_comm`; `klDivD_pos`
  (CrossEntropyKL.lean:289), `klDivD_self` (:242).
- kind: genuine-theorem + counter-model. est_loc: 150 as compiled; 300-400 with the n-step induction.
- self_check: vacuity: `hac` holds with v = prior, w = any posterior of it (posterior ≪ prior); circularity none;
  conditional-form no; hidden constraints: `klPostTo` is 0 on zero-evidence outcomes, which is harmless because they are
  weighted by evidence 0; discreteness is essential for the H(prior) cap. Counterexample search: numeric residual 1.8e-15.
- novelty: known. Lindley 1956 Theorem 2 and Sun, Gomez, Schmidhuber 2011 ("the information gain is additive in
  expectation"), both in the digest. The pointwise failure is folklore. Formalisation only.
- risk: read as "Bayesian surprise can be farmed by oscillating beliefs" it overclaims: a coherent Bayesian cannot choose its
  data, and in expectation nothing is gained. State it as path-dependence, not as an exploit.

## C9. `infoGain_sub_predictiveInfo` (+ `predictiveInfo_le_infoGain`, `expected_reward_chain`) — COMPILED

- paper_section: S2.1.
- claim_compiled: "An inherent assumption of this approach is that in realistic worlds a better explanation of the past can
  only help to better predict the future".
- informal: for a coherent Bayesian (past X ~ K₁ θ, future X' ~ K₂ θ, independent given θ) the expected out-of-sample
  log-loss saving from updating on X is I(X;X') ≥ 0, and I(X;Θ) − I(X;X') = E_{x'}[I(X;Θ | X' = x')] ≥ 0. So in expectation
  the paper's assumption is a theorem, and the improvement in predicting the future is at most the information gained
  about the model: 0 ≤ I(X;X') ≤ I(X;Θ) ≤ H(X).
- new defs: `predJoint`, `condPast`, `condInfoGain`.
- lean (compiled):
    theorem infoGain_sub_predictiveInfo (w : FinDist Θ) (K₁ : Θ → FinDist X) (K₂ : Θ → FinDist X') :
      mutualInfo (FinDist.mixJoint w K₁) - mutualInfo (predJoint w K₁ K₂)
        = ∑ x', evidence w K₂ x' * condInfoGain w K₁ K₂ x'
    theorem expected_reward_chain (w : FinDist Θ) (K₁ : Θ → FinDist X) (K₂ : Θ → FinDist X') :
      0 ≤ mutualInfo (predJoint w K₁ K₂) ∧ mutualInfo (predJoint w K₁ K₂) ≤ mutualInfo (FinDist.mixJoint w K₁) ∧
      mutualInfo (FinDist.mixJoint w K₁) ≤ H (FinDist.mixJoint w K₁).fst
- proof route: factor the (past, future) joint as a channel joint over the future (`predJoint_eq_mixJoint`), apply C2's
  chain rule twice, `mutualInfo_nonneg` (JointDistribution.lean:270), `mutualInfo_le_H_left` (:304).
- kind: genuine-theorem. est_loc: 200.
- self_check: vacuity: no hypotheses. Circularity none. Hidden constraints: "expected out-of-sample saving = I(X;X')" is
  `expected_bayesSurprise_eq_mutualInfo` (probes/shannon_01, compiled there) at β := X'; I did not re-state it against
  `predJoint`, so the identification of `mutualInfo (predJoint ..)` with a log-loss saving is by instantiation, not a
  separately compiled lemma. Degenerate models: X' trivial gives I(X;X') = 0; K₂ = reveal-of-θ gives equality.
  Counterexample search: numeric residual 9e-16, 0 chain violations in 4000 mixtures.
- novelty: textbook (data-processing inequality via concavity of entropy). New packaging as the compiled form of S2.1.
  The pointwise failure (an update that worsens the next prediction) is the C8 witness read forwards; not separately stated.
- risk: "coherent Bayesian" is the whole content of the hypothesis. The paper's caveat ("curiosity may actually be harmful")
  is about external tasks and misspecified worlds, which this theorem does not touch.

## C10. `parts_to_whole_progress_eq_mutualInfo` (+ `..._eq_zero_iff`) — COMPILED, DEFINITIONAL

- paper_section: S3.11-3.13.
- claim_compiled: "the observer's subjective description of the result is shorter than the sum of the lengths of the
  descriptions of the parts, due to some previously unnoticed regularity shared by the parts".
- informal: an observer who coded the two parts separately and then learns the joint saves, in expectation, exactly the
  mutual information; under a full-support product this is 0 iff the parts are independent.
- lean (compiled):
    theorem parts_to_whole_progress_eq_mutualInfo (d : FinDist (α × β)) :
      crossEntropy d (d.fst.prod d.snd) - crossEntropy d d = mutualInfo d
    theorem parts_to_whole_progress_eq_zero_iff (d : FinDist (α × β)) (hfull : ∀ x, 0 < (d.fst.prod d.snd).prob x) :
      crossEntropy d (d.fst.prod d.snd) - crossEntropy d d = 0 ↔ d = d.fst.prod d.snd
- proof route: `crossEntropy_prod_marginals` (JointDistribution.lean:323), `crossEntropy_self'` (CrossEntropyKL.lean:303),
  `mutualInfo_eq_klDivD_prod` (JointDistribution.lean:244), `klDivD_eq_zero_iff` (CrossEntropyKL.lean:258).
- kind: definitional (two rewrites and `rfl`). est_loc: 20.
- self_check: no hypotheses on the first; `hfull` instantiable (any joint with full-support marginals); Shannon mutual
  information is exactly subadditive, unlike plain K (seed s11's logarithmic-term worry does not arise here, which is
  also why this says nothing about K). Positive-MI witness now exists (`mutualInfo_reveal`, C3).
- novelty: textbook.
- risk: thin. It imports an objective joint d (shannon map trap T9); "funny" does not appear in the type.

---

## Slate as returned (StructuredOutput numbering; C4 is folded into C2)

 1 reward_ladder                                   [C1]  S4.1-4.3   genuine     COMPILED
 2 expected_surprisal_eq_infoGain_add_noise        [C2+C4] S3.5,S4  genuine+counter-model COMPILED
 3 noise_boredom_is_model_relative                 [C3]  S3.5/S3.8  counter-model COMPILED
 4 stepReward_eq_kl_drop                           [C5]  P3,S4.3,S6 genuine+counter-model COMPILED
 5 total_reward_eq_static_regret_iff               [C6]  P3,S6      genuine     COMPILED
 6 bayes_total_reward_ledger                       [C7]  S3.5,S3.13 genuine     COMPILED
 7 expected_klPostTo_split                         [C8]  S4.3       genuine+counter-model COMPILED (n-step uncompiled)
 8 infoGain_sub_predictiveInfo                     [C9]  S2.1       genuine     COMPILED
 9 parts_to_whole_progress_eq_mutualInfo           [C10] S3.11-13   definitional COMPILED

## Seeds: disposition from this lens

- s1 kept, sharpened to C5/C6 (Shannon instantiation, regret reading, equality case). "Deferring learning raises the reward"
  is the same corollary; with a hold-then-jump learner the lump is n·KL(p̂_n ‖ r) (follows from C5; not separately compiled).
- s2 repaired: in Bayesian form the sign flip is C3 (memorising class: maximal surprise from noise) against C7's
  `bayes_lifetime_curiosity_le_of_type` (model cost log(1/w) caps it). The one-part/two-part pair over K belongs to another lens.
- s3 Bayesian form is C7's upper bound; the Nat-valued counting form is another lens.
- s5 is C1's `noise_separation` (pointwise) and C2's `noise_world_rewards` (expectation). Compiled.
- s6 first half was already compiled in probes/shannon_01; second half is C8.
- s7 already compiled in probes/mdl_economy_hooks.lean (H2a-c); the per-string form is C5. Not re-listed.
- s8 Bayesian form is C3. s11 Shannon form is C10 (definitional). s4, s9, s10, s12-s16: not this lens.

## Not attempted / open

- Asymptotics: ML learner's cumulative eq.-(5) reward on a stationary source grows like log n while the cumulative 1995 KL
  reward converges (heuristic: step reward is (t+1)·O(1/t²) against O(1/t²)). UNCOMPILED, not attempted; would need
  central-binomial or Stirling bounds. This would separate the two reward measures on S6 question 2.
- Convergence of the Bayes learner's total to log(1/w θ). UNCOMPILED.
- A strict witness for all three inequalities of C1 at once: hand arithmetic only (0.131 < 0.223 < 0.693).
- n-step induction for C8.

DONE
