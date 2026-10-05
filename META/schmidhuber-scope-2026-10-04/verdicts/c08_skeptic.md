# c08 skeptic checkpoint (2026-10-04)

Role: mathematical skeptic for c08. Probe under attack: META/schmidhuber-scope-2026-10-04/probes/c08.lean (643 lines).

## 1. Recompile (reproduced)
- Command: `lake env lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false probes/c08.lean`, exit 0, 1.9 s wall.
- Output saved: probes/c08_skeptic_recompile.out. All nine `#print axioms` lines read [propext, Classical.choice, Quot.sound]; byte-identical to the prober's probes/c08.out apart from my `time` line.
- grep of c08.lean for sorry / axiom / native_decide / admit: no hits. Prober status "proved, pure kernel" REPRODUCED.
- In-tree deps read, not trusted: mutualInfo = H fst + H snd - H joint (JointDistribution.lean:215), klDivD = sum p log(p/q) (CrossEntropyKL.lean:125), crossEntropy (:120), mutualInfo_nonneg (JointDistribution.lean:270), mutualInfo_le_H_left (:304), klDivD_nonneg_of_absolutelyContinuous (:224), crossEntropy_self' (CrossEntropyKL.lean:303).


## 2. Second skeptic (2026-10-05), resuming. Section 1 re-verified
- Recompiled probes/c08.lean again: exit 0, no error/warning lines, nine `#print axioms` lines all [propext, Classical.choice, Quot.sound]. grep for sorry / native_decide / ^axiom in c08.lean: no hits.

## 3. Vacuity / conditional form / definitional
- Only hypothesis anywhere in a headline is `hac` (c08.lean:249, :502). Satisfiable: v = w (used at c08.lean:618). FinDist is inhabited on Fin 2 (halfHalf, c08.lean:302). Empty Fintype cannot carry a FinDist (sum_one), so no empty-type trap.
- No structure whose fields are the conclusion; no conclusion among hypotheses. mixJoint / predJoint / bayesUpdate are the standard objects; `condInfoGain` (c08.lean:110) is mutualInfo of the posterior mixture, i.e. really I(X;Θ | X`=x`) under conditional independence. Not rigged.
- infoGain_sub_predictiveInfo is a genuine chain-rule identity (proof c08.lean:168-215 goes through H_mixJoint, predJoint_eq_mixJoint); not rfl/unfold.
- expected_reward_chain: outer two conjuncts are in-tree lemmas (mutualInfo_nonneg JointDistribution.lean:270, mutualInfo_le_H_left :304) instantiated; only the middle one (data processing) is new.
- expected_logLoss_saving_bounds is a one-line corollary (c08.lean:438-439).

## 4. KERNEL-CHECKED: the S2.1 reading holds ONLY averaged over the learner`s own prior
- probes/c08_skeptic_truth.lean (verbatim copy of c08.lean + additions), output probes/c08_skeptic_truth.out, exit clean, axioms [propext, Classical.choice, Quot.sound].
- `saving_negative_under_truth`: Θ = Fin 3 (fair coin, always-0, always-1), uniform prior, K1 = K2. With the TRUE hypothesis = fair coin (inside the prior`s support, well-specified), the expected out-of-sample log-loss saving  Σ_{x,x`} K(0)(x) K(0)(x`) [ -log ev(x`) + log predAfter(x,x`) ]  is < 0 (value (1/2) log(5/9)). The prior predictive already equals the truth; every observation moves the predictor away.
- So `predictiveInfo_eq_expected_logLoss_saving` / `expected_logLoss_saving_bounds` do NOT say "a better explanation of the past helps predict the future" in any world; they say the learner EXPECTS it to, under its own mixture. The docstring at c08.lean:390-393 says "drawn from the learner`s own mixture" (honest), but the heading "S2.1 as a theorem (expectation form)" (c08.lean:429) and the informal claim omit which expectation. This is the standard nonnegativity of expected value of information (Lindley 1956, unfetched), not a statement about realistic worlds.

## 5. KERNEL-CHECKED: `hac` is necessary in expected_klPostTo_split
- probes/c08_skeptic_hac.lean, output probes/c08_skeptic_hac.out, clean, axioms standard.
- `split_fails_without_ac`: w = (1/2,1/2), v = (1,0), fully revealing K. LHS = 0, RHS = (1/2) log 2. So the hypothesis is not removable under the in-tree klDivD junk convention (log(x/0) = 0); closes the prober`s "NOT CHECKED" item 3. Consequence: `klPostTo w v` is a KL divergence only under hac; without it it can be negative junk.

## 6. Degenerate / worst-case
- Θ one-point, or K1 constant, or K2 constant (predictiveInfo_const_future c08.lean:443): whole chain collapses to 0 = 0 = 0 ≤ H(X). The file contains NO instance with 0 < I(X;X`) or I(X;X`) < I(X;Θ) strictly; strictness NOT CHECKED by me either (c09 has a positive-mutualInfo witness per merged.md). A ship version needs one strict witness or the chain is compatible with reading "all three are zero".
- n = 0 in Part D: 0 = klDivD w w ≤ H w. Fine.
- Part D scope: one observation alphabet X for all steps, deterministic history-dependent kernel, FINITE Θ. The "curiosity budget ≤ H w" is a finite-hypothesis-class statement; for the paper`s program-space compressors H(prior) need not be finite. No joint law over histories is built, so "= I(history;Θ)" is not stated (prober disclosed, c08.lean:458).
- infoGain_not_additive_pointwise is a closed fact about one path on Fin 2 with an i.i.d. kernel; it states net = 0 and two positive steps, from which non-additivity follows; fine as a counter-model, name slightly larger than statement.

## 7. Strength
- Missing symmetric bound I(X;X`) ≤ I(X`;Θ) (same proof with roles swapped); uncompiled.
- Equality cases not stated.
- Mathematics is textbook (data-processing inequality, chain rule, KL compensation identity). Novelty = compiled in-tree form only.

## 8. Verdict
Lean statements: SOUND, not refuted. Informal headline "in expectation the paper`s assumption is a theorem": must be qualified "in the learner`s own prior expectation"; kernel-checked counterexample under a fixed true hypothesis in the support. Repair = wording, plus ship `saving_negative_under_truth` and `split_fails_without_ac` as companions, plus one strict witness.

DONE
