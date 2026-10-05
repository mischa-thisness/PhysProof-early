c06 prober: file assembled from designer core + prober additions (uncompiled yet)

## c06 prober checkpoint (2026-10-04)
- In-tree reuse check: grep of PhysProof/ finds no existing symCount / empirical / codeLen / stepReward / biasCoin; FinDist, infoContent (ShannonEntropy.lean:152), H, crossEntropy (CrossEntropyKL.lean:120), klDivD (:125), FinDist.dirac (ShannonEntropy.lean:234) reused or available.
- STATEMENTS ELABORATE AND ARE PROVED: probes/c06.lean (447 lines) exit 0, no sorry, no error. Output in probes/c06.out. All 14 #print axioms lines read [propext, Classical.choice, Quot.sound].
  Core carried from design_bayesian_core_03_prequential.lean (statements unchanged from the candidate sketch): stepReward_eq_kl_drop, stepReward_ml, reward_not_monotone_in_improvement, total_reward_eq, total_reward_le_static_regret, total_reward_eq_static_regret_iff, total_reward_sub_of_same_final, stepReward_of_no_update.
- Counterexample search (prober additions, all kernel-checked):
  * stepReward_ml_fails_without_ac: the genuine ML learner on data 0,1 at t=1 (first sight of symbol 1) satisfies hml, yet reward = -2 log 2 < 0 and (t+1)*KL = -log 2. So hac is load-bearing and the claim "ML learner reward = (t+1) KL >= 0" is FALSE at every first-seen symbol in the tree's log 0 = 0 arithmetic. Consequence: a pure ML learner (q_t = empirical_t) NEVER satisfies hac at a first occurrence; the theorem applies to it only on steps whose newest symbol was seen before.
  * stepReward_ml_witness: hml and hac jointly satisfiable with strictly positive reward (fair coin -> point mass on all-zeros data, t = 0). Not vacuous.
  * static_regret_iff_fails_without_full_support: n = 1, data 0, learner frozen at point mass on 1: equality side holds (0 = 0 via log 0 = 0) but empirical != q n. hfull is load-bearing for the "->" direction.
  * stepReward_eq_kl_drop_of_ac: h0/h1 full support can be weakened to absolute continuity w.r.t. the empirical law (strictly stronger theorem, proved).
  * Degenerate: total_reward_zero (empty history), stepReward_of_subsingleton (one-point alphabet => reward 0). No Nat subtraction anywhere (all reals).
  * reward_not_monotone_in_kl_drop: the S6 counter-model restated in KL currency (KL drop smaller at step 10 than step 1, reward larger). Proved from stepReward_eq_kl_drop + designer's witness.
- Mutation control: factor (t+2) planted in stepReward_eq_kl_drop -> compile fails (1 error line). Liveness only.
- NOT checked: designer's numeric residual; novelty/literature claims; Markov/sequence model classes; the paper's long-version C_l = l(p) code length.
- Caveats for landing: reward_not_monotone_* is about eq.-(5) accounting on a hand-built learner (lateLearner is not an ML or Bayes learner); "improvement" is per-symbol log-prob gain = KL drop to the empirical law. total_reward_sub_of_same_final is a two-line corollary of total_reward_eq. crossEntropy_eq_H_add_kl_of_ac duplicates the in-tree lemma's proof with a weaker hypothesis and should replace/generalise CrossEntropyKL.lean:186 at landing rather than sit beside it.
DONE
