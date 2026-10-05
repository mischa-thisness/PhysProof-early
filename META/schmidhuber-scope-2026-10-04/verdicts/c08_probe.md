# c08 probe checkpoint (2026-10-04)

File: META/schmidhuber-scope-2026-10-04/probes/c08.lean ; output: probes/c08.out

1. In-tree reuse. grep of PhysProof/ for mixJoint, bayesUpdate, "def evidence", klPostTo, predJoint: no hits.
   Reused in-tree: FinDist, H, klDivD, crossEntropy, crossEntropy_self', klDivD_self, klDivD_pos,
   mutualInfo, mutualInfo_eq_klDivD_prod, mutualInfo_nonneg, mutualInfo_le_H_left, mutualInfo_prod,
   klDivD_nonneg_of_absolutelyContinuous, prob_le_fst/snd, prob_le_one.
2. Statements elaborate: the four sketched theorems stand exactly as sketched (designer files 05 + 04 merged
   into one file; one namespace, no duplicate defs).
3. Counterexample / degenerate search:
   - constant future kernel: predictiveInfo_const_future PROVED (I(X;X') = 0), consistent with the chain.
   - n = 0 horizon: totalGain = 0 <= H w, consistent.
   - zero-evidence outcomes: handled by case split in every proof; no hypothesis needed.
   - hac in expected_klPostTo_split: satisfiable (v = w). Whether the identity FAILS without hac: NOT CHECKED
     (paper argument says it does, because Lean's log(x/0) = 0 drops terms; no kernel refutation written).
   - strictness of I(X;X') <= I(X;Θ) on a concrete instance: NOT CHECKED.
   - reveal-of-θ equality case: NOT CHECKED in Lean.
4. Proved, first compile, exit 0, zero errors/warnings/sorry:
   A. infoGain_sub_predictiveInfo, predictiveInfo_le_infoGain, expected_reward_chain
   B. expected_klPostTo_split, infoGain_not_additive_pointwise
   C. (new) predictiveInfo_eq_expected_logLoss_saving: mutualInfo (predJoint ..) = expected
      [-log prior-predictive(x') - (-log posterior-predictive(x'))] -- closes the candidate's
      "by instantiation, verifier task" disclosure. expected_logLoss_saving_bounds: 0 <= saving <= I(X;Θ).
   D. (new) n-step form, previously UNCOMPILED: totalGain / netGain by recursion on the horizon with a
      history-dependent kernel K : List X -> Θ -> FinDist X.
      netGain_eq_totalGain_add (needs hac), netGain_le_crossEntropy, totalGain_nonneg,
      totalGain_le_prior_entropy: 0 <= totalGain = netGain(v := w) <= H w.
      CHANGE vs sketch: tree-recursive expectation, NOT "mutualInfo (joint of (history, Θ))"; no joint law
      over histories is constructed. Stronger than the sketch in one way (experiments may depend on history).
5. #print axioms: all nine printed theorems depend on [propext, Classical.choice, Quot.sound] only.

DONE
