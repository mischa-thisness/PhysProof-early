# c07 probe checkpoint (reward_ladder / expected_surprisal_eq_infoGain_add_noise)

- Read design_bayesian_core_01_mixture.lean, _02_witnesses.lean, merged_02_surprise_defs_agree.lean,
  design_adversary_05_shannon.lean and their .out files (all pure-kernel per recorded output).
- In-tree reuse: FinDist, H, dirac, uniformDist (ShannonEntropy.lean:108,155,234,175); klDivD, klDivD_self,
  klDivD_pos, gibbs_strict, skewCoin (CrossEntropyKL.lean:125,242,289,319,391); fst, snd, prod, mutualInfo,
  klDivD_nonneg_of_absolutelyContinuous, mutualInfo_eq_klDivD_prod, mutualInfo_prod
  (JointDistribution.lean:109,116,141,215,224,244,360).
- GAP FOUND in the candidate as sketched: `expected_surprisal_eq_infoGain_add_noise` is stated with
  `mutualInfo` and `H fst`; nothing in the bayesian_core files proves that mutualInfo IS the expectation of
  the pointwise infoGain. The adversary file has that bridge for the joint form. Plan: c07.lean carries both
  bridges so the name is earned.
- Plan for additions: strict witness (all three inequalities strict at once, previously hand arithmetic),
  exists_evidence_pos (non-vacuity), deterministic collapse, pointwise decomposition, unguarded-iff refutation,
  same-prior two-channel form of the ranking witness.

## Result (compile iteration 1 of 1; exit 0; output saved to probes/c07.out)

- probes/c07.lean (651 lines by wc -l) kernel-checks with no error, no warning, no sorry.
  All 18 `#print axioms` lines read exactly [propext, Classical.choice, Quot.sound].
- STATEMENTS: every theorem of the candidate sketch elaborates and is proved as sketched, with one
  cosmetic change: namespace SchmidhuberScope.C07 and plain `mixJoint` / `reveal` instead of
  `FinDist.mixJoint` / `FinDist.reveal` (a scoping file should not add names to the tracked namespace).
- Proved, from the sketch: predictionGain_eq_infoGain_add_kl, reward_ladder, noise_separation, H_mixJoint,
  expected_surprisal_eq_infoGain_add_noise, infoGain_eq_surprisal_iff, surprisal_and_infoGain_rank_oppositely,
  bayesSurprise_mixJoint.
- Proved, NEW in this file:
  * exists_evidence_pos — non-vacuity of `0 < evidence w K x` (was prose in the self-check).
  * reward_ladder_strict_witness — all three inequalities strict at once at prior (1/2,1/2),
    hypotheses (3/4,1/4),(1/4,3/4), x = 0: 3/4 log 3 - log 2 < log 5 - 2 log 2 < log 2
    (was "hand arithmetic only (uncompiled)").
  * expected_surprisal_eq_H and expected_infoGain_eq_mutualInfo — the two bridges showing H(X) and I(X;Θ)
    ARE the evidence-weighted means of the pointwise surprisal / infoGain; and the combined
    expected_surprisal_eq_expected_infoGain_add_noise stated purely in the pointwise rewards.
    Without these the name "expected_..." was a reading, not a theorem.
  * surprisal_eq_infoGain_add_posterior_noise — pointwise decomposition
    surprisal = infoGain + Σ post(θ)·(-log K θ x).
  * ladder_collapses_of_deterministic — if every K θ gives x mass 0 or 1, infoGain = predictionGain = surprisal.
  * unguarded_iff_is_false — control: dropping `0 < w.prob θ` from the iff makes it false (kernel-checked witness).
  * surprisal_and_infoGain_rank_oppositely_channels — the witness restated as same prior + two channels
    (the sketch form quantifies over arbitrary joints; it is now a corollary).
- COUNTEREXAMPLE SEARCH: none found against the sketch. Degenerate cases covered by theorems rather than by
  search: zero prior mass / zero likelihood (no full-support hypothesis anywhere), constant likelihood
  (noise_separation), deterministic likelihood (collapse), strictness (witness), unguarded iff (refuted).
  Not checked: empty Θ or X (FinDist on an empty type is uninhabited, so those cases are vacuous by
  construction, not by hypothesis); the designer's 4000-mixture numeric search was not re-run.
- Lean-convention caveat: the pointwise decomposition and the collapse use `Real.log 0 = 0` only on terms
  with posterior mass 0, where the real-analysis convention 0·∞ = 0 gives the same value.
- Scope caveats unchanged from the candidate: predictionGain is the single-datum one-part quantity;
  the ranking witness compares two one-shot channels, no policy / RL object; all expectations are under the
  agent's own mixture, not a true source.

DONE
