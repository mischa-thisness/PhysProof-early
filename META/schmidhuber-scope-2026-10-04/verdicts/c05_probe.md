# c05 probe checkpoint (prober, 2026-10-04)

- M1. Read designer file probes/design_bayesian_core_03_prequential.lean (605 lines) + its .out. All four c05 targets already
  proved there. c06 defs (symCount, empirical, codeLen, stepReward, total_reward_eq) are NOT in tree (grep of PhysProof/ for
  def mixture|empirical|codeLen|stepReward|lik|seqEvidence|bayesPred|bayesLearner|postWeight|seqPosterior: 0 hits), so c05.lean restates them.
- M2. probes/c05.lean assembled (designer lines 14-513 + prober additions). First compile: exit clean, 0 errors, only
  unused-section-variable / unused-variable linter warnings.
- M3. STRENGTHENING proved: netInfoGain_le_total_reward_of_weighted = the lower bound with `hall` DROPPED
  (Jensen restricted to the posterior's support via new lemma weighted_log_le_log_sum; lik_factor_pos).
- M4. Corollary proved: bayes_total_reward_nonneg (cumulative reward >= 0 on every string), via in-tree
  klDivD_nonneg_of_absolutelyContinuous (JointDistribution.lean:224).
- M5. Counterexample search on the INFORMAL claim ("finite lifetime budget", S3.13 / S6 q2). Found and kernel-checked:
  class {coin P(0)=1/4, coin P(0)=3/4}, uniform prior, data 0,1,0,1,...  =>  alt_total_reward: total after 2m symbols
  = m * log(4/3) EXACTLY. Consequences proved: alt_total_reward_pos (nonvacuity, ledger not 0=0);
  alt_total_reward_exceeds_prior_surprisal (after 6 symbols total > -log w(theta) for EVERY theta);
  alt_total_reward_unbounded (forall B, exists n, B < total). So the four formal statements stand as sketched, but
  "lifetime curiosity is bounded by what the prior charged for the truth" is FALSE off-class and must stay conditional
  on empirical law in the class (bayes_lifetime_curiosity_le_of_type). Hand check (NOT kernel-checked): on this family
  the upper bound reads log 2 + m*log(4/3), so the linear misfit slope of bayes_lifetime_curiosity_le is attained exactly.
- M6. Degenerate control: total_reward_of_constant (non-moving learner earns 0).
- M7. Second compile: exit 0, 0 errors, 0 sorry, 10 linter warnings (unused section vars / unused binder).
  Output saved probes/c05.out. #print axioms for all 17 listed theorems: [propext, Classical.choice, Quot.sound] only.
- Statement changes vs sketch: NONE for the four named theorems (verbatim from designer file). Additions only.
- Not checked: literature novelty of the ledger identity; expectation-over-data versions; continuous parameter classes;
  mixture re-scoring reading (different C s t).
DONE
