# c09 probe checkpoint (prober, 2026-10-04)

File: META/schmidhuber-scope-2026-10-04/probes/c09.lean ; output: probes/c09.out

1. Sources read: ShannonEntropy.lean (uniformDist :175, H_uniform_eq_log_card :184, H_le_log_card :199, dirac :234, H_dirac :244),
   CrossEntropyKL.lean (klDivD :125, klDivD_self :242, klDivD_pos :289), JointDistribution.lean (fst/snd/prod :109-159,
   mutualInfo :215, klDivD_nonneg_of_absolutelyContinuous :224, mutualInfo_eq_klDivD_prod :244, mutualInfo_nonneg :270,
   mutualInfo_le_H_left :304, mutualInfo_prod :360). Prior probes design_bayesian_core_02, design_adversary_05, merged_02 read.
2. Statements: all sketched statements elaborate unchanged. Only change vs sketch: `reveal`/`mixJoint` live in namespace
   SchmidhuberScope.C09 as plain defs (not `FinDist.reveal`), so `mutualInfo (reveal p)` instead of `mutualInfo p.reveal`.
3. Counterexample search:
   - card X = 1: separation collapses (both values 0). Kernel-checked as `no_separation_at_card_one` /
     `mutualInfo_eq_zero_of_card_fst_eq_one`. The non-strict existential stays true (log 1 = 0); strict version needs 2 <= card X.
   - zero-evidence observations: bayesSurprise = 0 by the `dif_neg` convention; the iff survives (term weighted by 0).
   - the iff has no hypotheses; both sides inhabited (prod joints: 0; noiseOrBias: > 0). No counterexample found.
   - noiseOrBias evidence is (5/8, 3/8), NOT uniform: kernel-checked `noiseOrBias_fst_ne_uniform`. So "surprised by a fair coin"
     is about a source outside the learner's own marginal (wording caveat, not a falsity).
4. Proof: whole file compiled on FIRST compile, exit 0, no errors, no warnings, no sorry. 18 `#print axioms` lines, all
   [propext, Classical.choice, Quot.sound].
5. New in this file beyond the earlier probes (all proved): bayesSurprise_reveal (pointwise surprise = -log p x),
   bayesSurprise_reveal_uniform, noise_boredom_pointwise (pointwise two-observer statement, stronger than expectation-level),
   mutualInfo_le_log_card_fst (the two observers are the extremes 0 and log|X|), mutualInfo_eq_zero_of_card_fst_eq_one,
   no_separation_at_card_one, noise_boredom_is_model_relative_strict (was UNCOMPILED in the candidate; now proved),
   noiseOrBias_fst_ne_uniform.
6. Not done: no mutation control planted; novelty citations (Lindley 1956, Orseau-Lattimore-Hutter 2013) unfetched by me.
DONE
