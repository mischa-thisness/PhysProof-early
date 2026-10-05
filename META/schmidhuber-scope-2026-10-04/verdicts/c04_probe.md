# c04 probe checkpoint (prober, 2026-10-04)

- Read prior probes: merged_01_accounting_core.lean (generic R core, .out shows pure kernel axioms),
  design_adversary_03_regret.lean, _07_intree_ties.lean, _09_controls.lean,
  design_algorithmic_core_03_budget.lean part B (discount counter-model). No .out files exist for the
  adversary files, so their "compiled" status is re-checked here by re-assembling into probes/c04.lean.
- Plan: one file c04.lean = generic core + R-valued adversary corollaries + FinDist ties + controls, plus
  NEW items: general-C procrastination_gap (equality, not just inequality), discounted total of the
  one-switch learner tied to the real reward sum (the designer iff was bare algebra on gamma^k*(k*g),
  and the true discount exponent is k-1, not k), non-vacuity witness, general-C refutation of the
  hypothesis-free statement.
- STATEMENT ELABORATES + PROVED: probes/c04.lean (427 lines) compiles, exit 0, 2 compile iterations
  (one repair: `simp [this]` left a goal in discountedProgress_switch; replaced by `rw [if_neg this, mul_zero]`).
  Output saved to probes/c04.out. 24 `#print axioms` lines, every one [propext, Classical.choice, Quot.sound].
  No sorry in the file.
- COUNTEREXAMPLE SEARCH: (a) hypothesis-free procrastination kernel-REFUTED in general-C form
  (`procrastination_needs_hhelp`, C = addCode 0 (fun s _ => if s = 1 then 5 else 0), n = 2).
  (b) n = 0 and constant-compressor degenerate cases: both totals 0 (examples compile).
  (c) hhelp non-vacuous and strict: `hhelp_witness` (l s i = 1/(s+1), n = 3: eager 13/12, lazy 9/4).
  (d) discounted: `discount_reverses_procrastination` (gamma = 1/4, C over Z) compiles.
  No Nat subtraction anywhere (R is an additive group). Core conservation law has no hypotheses to be vacuous.
- NEW beyond the designer/merger files:
  * `procrastination_gap` for GENERAL C as a hypothesis-free EQUALITY (lazy - eager = online saving).
  * `discountedProgress_switch` + `discounted_switch_deferral_iff`: the discount boundary tied to the actual
    discounted reward sum of the one-switch learner. FINDING: the designer's `discounted_deferral_pays_iff`
    is bare algebra with weight gamma^k on a switch at k; the real weight is gamma^(k-1) (reward of step t+1
    is weighted gamma^t). Off by one common factor gamma, so the iff condition is unchanged, but the
    designer statement was not connected to any reward sum until now.
  * `sandbagging_unbounded_with_hhelp`: the sandbagging witness SATISFIES hhelp (it is a lazy learner with a
    bad start), so hhelp does not exclude sandbagging; only a marginal-cost bound does
    (`progress_le_of_marginalBound`).
- NOT checked: expected-form tie without the full-support hypothesis hq (in-tree crossEntropy_eq_H_add_kl
  needs it, CrossEntropyKL.lean:186); the long paper's C_l = l(p) non-additive form; any literature claim.
DONE
