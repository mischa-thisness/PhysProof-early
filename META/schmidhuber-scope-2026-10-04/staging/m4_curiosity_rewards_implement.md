# m4 CuriosityRewards implement checkpoint (2026-10-05)

- Started. Read c07/c08 verdicts.
- Read BayesMixture in full, probes c07/c08/skeptic/critic_02, critic Step 4, lit prior_art (Bellemare c2, Lindley c4 FETCHED). Plan: rebase on Bayes defs; use in-tree uniformDist/dirac/skewCoin for witness data; no surprisal def (use infoContent).
- Milestone 1: Parts 1-7 + first witness lemmas compile, 0 errors 0 warnings (one fix: double mul_zero rewrite).
- Milestone 2: all witnesses (c08 strict chain, path non-additivity, saving_negative_under_truth, split_fails_without_ac, c07 strict ladder, ranking, known joke witness + noisy control, forkK control) compile 0/0.
- Milestone 3: header blocks (@dashboard id curiosity_rewards, NARRATIVE w/ WHAT IS NOT CLAIMED, PLAIN conf 70 + svg, REFERENCES from FETCHED lit entries), inline tests, guards (62 no_sorry, 12+62 pure_kernel). Compile 0 errors 0 warnings. Temp #print axioms: all 74 decls [propext, Classical.choice, Quot.sound].
- Renames vs spec: infoGain_sub_predictiveInfo -> expected_infoGain_sub_predictiveInfo; predictiveInfo_le_infoGain -> predictiveInfo_le_expected_infoGain (name trap: the quantity is I(X;Θ), the expected gain); expected_reward_chain -> predictiveInfo_chain; swing_ev0prime -> swing_ev0_retold.
- Milestone 4: gates (root/file modes, no production report written): construction-tautology 1 finding (example rfl at horizon 0), disclosed in its docstring -> 0 undisclosed; degenerate-witness 0; name-claim 0; tautology-audit 0; conditional-form 0/62; exfalso 0; module-header CONFORMING; dashboard-yaml-lint (cwd staging) 6/6 valid. Outputs: m4_curiosity_rewards_gates.out.
- Prose softened: S4.1 identification as modelling choice; PLAIN counter-model statement limited to one page, on average.
- Rename negMulLog_pos_of_mem_Ioo -> negMulLog_pos_of_pos_of_lt_one (hypotheses are two inequalities).
- Final: staged file 1633 lines, 62 theorems + 12 defs, compile exit 0, 0 errors, 0 warnings (m4_curiosity_rewards_final_compile.out); temp #print axioms copy: 74/74 [propext, Classical.choice, Quot.sound] (m4_curiosity_rewards_axioms.out); temp copy deleted. Guard name sets identical (62 no_sorry = 62 theorems; pure_kernel = 62 theorems + 12 defs).
DONE
