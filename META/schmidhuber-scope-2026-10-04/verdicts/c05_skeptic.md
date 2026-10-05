# c05 skeptic checkpoint (2026-10-04)

Target: /home/mischa/projects/PhysProof/META/schmidhuber-scope-2026-10-04/probes/c05.lean (814 lines, read in full)

## F1. Recompile reproduced (skeptic, own run)
- Command: `timeout 300 lake env lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false .../probes/c05.lean`
- Result: exit 0, 1.9 s wall, no `error`, 10 linter warnings (unused section vars / unused binder / seq-focus), 17 `#print axioms` lines, every one `[propext, Classical.choice, Quot.sound]`.
- Output saved: probes/c05_skeptic_recompile.out. md5 of c05.lean at compile time: 9de361608326305347fb1c0c5e21cf44.
- Prober's status/axiom claim: REPRODUCED.


# Resumed skeptic run (2026-10-05)

## F2. Recompile re-verified
- c05.lean md5 unchanged (9de361608326305347fb1c0c5e21cf44). Own run: exit 0, 0 "error" lines, 17 `#print axioms` entries, all
  `[propext, Classical.choice, Quot.sound]` (3 are line-wrapped in the output). grep for sorry / native_decide / ^axiom in source: 0.
  Output: probes/c05_skeptic_recompile2.out.

## F3. Skeptic checks file: probes/c05_skeptic_checks.lean (c05.lean:1-779 verbatim + additions), exit 0, 0 errors,
   all six sk_* theorems on the three standard axioms. Output probes/c05_skeptic_checks.out.

## F4. MAIN DEFECT (kernel-checked): the "ledger" has no theta in it
- `sk_bayesLearner_indep`: `bayesLearner w k x θ hw hk = bayesLearner w k x θ' hw' hk'` by `rfl`. LHS of the ledger is θ-free.
- `sk_ledger_theta_part`: for EVERY θ, `(log postWeight θ n - log w θ) + Σ infoContent (k θ) (x i) = - log (seqEvidence n)`.
  This is Bayes' rule in log form (postWeight is DEFINED as w·lik/ev at c05.lean:418-420). So the two "ledger entries"
  (information gain about θ; loss of θ) are one quantity `-log ev` split by adding and subtracting `log lik θ`.
- `sk_ledger_theta_free`: total reward = `-log ev(n) - codeLen(final predictive, n)`; proof is exactly
  `rw [total_reward_eq, online_loss_bayesLearner]`. The headline ledger = this + F4.2 by `linarith` (kernel-checked `example`).
- Consequence: `bayes_total_reward_ledger` is true but is a definitional re-expression. "Pointwise information gain about θ"
  can be 0 or negative while the total grows without bound (alt example: posterior = prior at every even n, total = m log(4/3)).
  The real content is the θ-free identity (mixture code length minus plug-in code length), which is telescoping
  (`total_reward_eq`; fixed-data telescoping has prior art per lit/prior_art.md) + the chain rule for mixture evidence.
  Grade: definitional (thin at best).

## F5. Upper bound is not the strongest of its kind (kernel-checked repair)
- `sk_lifetime_le_sharp`: total ≤ -log w θ + n·(KL(emp‖kθ) − KL(emp‖q_n)), same hypotheses. The headline discards
  n·KL(emp‖q_n) ≥ 0 via Gibbs.
- `sk_total_zero_of_degenerate_class`: if all hypotheses coincide, total = 0 for every x, n, while the headline bound reads
  -log w θ + n·KL(emp‖kθ), arbitrarily loose (linear in n). The sharp form gives -log w θ there.
- The bound is linear in n off-class, so it is not a "lifetime" bound; the prober's alt_total_reward_unbounded already shows
  no data-independent budget exists. On the alt family the headline bound is log 2 + m log(4/3) vs actual m log(4/3)
  (hand check, not kernel-checked) so the slope is attained there.

## F6. `bayes_lifetime_curiosity_le_of_type`: satisfiable but narrow; "lifetime" overstated
- Witness `sk_type_witness` (kernel-checked): empirical altData 2 = fair coin = skClass 0, full support, prior weight > 0.
- `htype` is a hypothesis at ONE n. It forces all symbol probabilities of kθ to be multiples of 1/n and every symbol to occur.
  It bounds the total at that n only; total reward is not monotone in n (step rewards can be negative), so nothing follows for
  other n. Numeric search (python, class {1/2, 3/4}, uniform prior, all binary strings of length 4/8/12 whose full-length type
  is in the class): bound log 2 held at full length as proved; max prefix total found 0.631 < log 2, so NO counterexample to an
  all-n reading was found in that small search. All-n reading: not proved, not refuted.

## F7. `netInfoGain_le_total_reward`: true, carries an unnecessary hypothesis
- `hall` is redundant: prober's `netInfoGain_le_total_reward_of_weighted` proves the same conclusion without it (recompiled).
  The headline should be replaced by the `_of_weighted` form. Content: one Jensen step on top of the θ-free identity. Degenerate:
  n = 0 gives 0 ≤ 0; one-point class gives 0 ≤ 0 (F5); nontrivial otherwise (KL(post‖prior) > 0 when posterior moves). klDivD here is a
  genuine KL since posterior ≪ prior.

## F8. `klDivD_mixture_le`: true, textbook, standalone
- One-step dominance (`Finset.single_le_sum` + log monotone); no support hypothesis needed; zero-probability conventions checked
  by reading: where Kθ(x)=0 the term is 0, where Kθ(x)>0 the mixture is >0. Not used by any other c05 theorem (the sequence
  analogue `online_loss_bayesLearner_le` is what feeds the chain). Tight iff w θ = 1 on the support. Standard Bayes-mixture
  regret bound; literature attribution unfetched by me.

## F9. Hidden hypotheses / type traps checked
- Real-valued code lengths in nats throughout (no ℕ subtraction, no ceiling); a claim about "bits" needs /log 2.
- `hk` (θ full support on ALL of α) is stronger than needed (positive evidence along x suffices) but harmless.
- Empty α / empty Θ: impossible given FinDist (sum = 1) and θ : Θ; no vacuity. Main-theorem hypotheses satisfiable: the
  prober's alt instance and F6 witness.
- i.i.d. finite class only; x is an arbitrary individual sequence; no expectation, no convergence, plug-in reading only.

## Verdict
No statement is false or vacuous. Refuted as a "genuine-theorem" headline: the named ledger is a definitional rewrite whose θ
cancels (F4); the lower bound has a redundant hypothesis (F7); the upper bound is not the strongest (F5); "lifetime" holds at one n (F6).
Repair: headline = `sk_ledger_theta_free` + `netInfoGain_le_total_reward_of_weighted` + `sk_lifetime_le_sharp`, with
`alt_total_reward_unbounded` as the stated limit; keep the θ-ledger only as a corollary labelled "Bayes' rule".
Not checked: literature novelty; all-n version of the in-class bound; expectation-over-data forms.
DONE
