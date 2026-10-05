# c04 skeptic checkpoint (2026-10-04)

Subject: /home/mischa/projects/PhysProof/META/schmidhuber-scope-2026-10-04/probes/c04.lean (427 lines)

## F1. Recompile reproduced
- Command: `lake env lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false .../probes/c04.lean`, exit 0, 2.97 s wall.
- Output saved: probes/c04_skeptic_recompile.out. Identical (diff, modulo timing lines) to the prober's probes/c04.out.
- All 24 `#print axioms` lines read [propext, Classical.choice, Quot.sound]. No sorryAx, no project axiom, no native_decide. Prober claim CONFIRMED.

---
# c04 skeptic, second run (2026-10-05; predecessor cut off after F1)

## F2. Recompile re-verified by me (not taken from F1)
- Same command as F1, run 2026-10-05: exit 0, 6.5 s wall. Output: probes/c04_skeptic_recompile2.out.
- 24 `#print axioms` lines, each exactly [propext, Classical.choice, Quot.sound].
- `grep -nE "sorry|^axiom|native_decide|admit" probes/c04.lean` : no hit (grep exit 1).
- F1 CONFIRMED. recompiled = true.

## F3. Paper-and-pencil reading of the statements (before my own kernel checks; each item is re-tested in F4+)
- Conservation law (c04.lean:47-54): summand of sum1 + sum2 = [C 0 (t+1) - C (t+1) (t+1)] - [C 0 t - C t t] = g(t+1) - g(t), g t := C 0 t - C t t.
  The reward's leading term `C t (t+1)` occurs with coefficient +1 in the reward sum and -1 in the saving sum and CANCELS.
  So the law is `a - c = (a - b) + (b - c)` summed; it places no constraint on how compressor t codes symbol t+1. LEAD: kernel-check with `C t (t+1)` replaced by an arbitrary `X t`.
- `procrastination` (c04.lean:120-126): by the hypothesis-free equality `procrastination_gap` (c04.lean:80-85) the conclusion is EQUIVALENT to `0 ≤ Σ s_t`
  (s_t = online saving summand); the hypothesis `hhelp` is `∀ t < n, 0 ≤ s_t`. The theorem is `Finset.sum_nonneg` after an identity. hhelp is sufficient, not necessary. LEAD: exact iff + witness with hhelp false, conclusion strict.
- `hhelp` at t = 0 is always an equality (both sides are C 0 1 - C 0 0), so `procrastination_strict` needs n ≥ 2 (hstrict impossible at t₀ = 0). Not a defect; hhelp_witness uses n = 3.
- `expected_lifetime_reward_zero_at_truth` (c04.lean:395-398): the code `fun _ _ => crossEntropy p p` is constant in the compressor index, so the total is 0 for ANY constant, truth or not, and `hp` is unused mathematically. LEAD.
- `sandbagging_unbounded(_with_hhelp)` (c04.lean:173-212): the INITIAL compressor is existentially free. With the initial compressor fixed, hhelp bounds the total by the hindsight gain (that is `procrastination` itself). The docstring "hhelp does not exclude it" is true only because the witness is a bad START, not a deliberate worsening. LEAD: fixed-endpoint versions.
- `expected_lifetime_reward_eq_cumulative_redundancy` (c04.lean:381-392): no expectation operator occurs; the per-symbol cost is replaced by `crossEntropy p (q s)` with q a FIXED sequence. For a learner whose q s depends on the data (every learner), E[ℓ_n(x_t)] ≠ crossEntropy p (q n) because q n was trained on x_t. LEAD: memorizer counterexample.
- `lifetime_reward_eq_regret` (c04.lean:375-378): `infoContent d i = - Real.log (d.prob i)` (ShannonEntropy.lean:152) and Real.log 0 = 0, no positivity hypothesis: an observed symbol the model called impossible is charged 0 nats. LEAD: witness.

## F4. My kernel checks, file 1: probes/c04_skeptic_01.lean (= verbatim copy of c04.lean + namespace `SchmidhuberScope.C04.Skeptic` appended)
Compiled 2026-10-05, exit 0, output probes/c04_skeptic_01.out; all 14 added `#print axioms` lines = [propext, Classical.choice, Quot.sound]; no sorry.
Instrument control: the first two compiles of this file exited 1 with real errors (split_ifs / linarith / abel), so a clean exit is not vacuous.
- F4.1 `law_blind_to_cross_term` PROVED: the conservation law holds verbatim with `C t (t+1)` replaced by an arbitrary `X : ℕ → R`.
  => The headline law does not constrain the reward's own leading term. It is add-and-subtract plus Finset telescoping. Grade: thin (true, hypothesis-free, non-vacuous, zero mathematical depth).
- F4.2 `procrastination_iff`, `procrastination_strict_iff` PROVED: eager ≤ lazy ⟺ 0 ≤ Σ online saving; eager < lazy ⟺ 0 < Σ online saving. Each is a 1-line rewrite of the prober's `procrastination_gap`.
  => `procrastination` = `Finset.sum_nonneg` applied to its own hypothesis; `procrastination_strict` = `Finset.sum_pos'`. The hypothesis hhelp is the termwise form of the conclusion.
- F4.3 `hhelp_not_necessary` PROVED (ℤ, nonneg code lengths, n = 3; per-symbol costs 10, 11, 0): hhelp FALSE at t = 1, yet eager < lazy strictly.
  => hhelp is sufficient, not necessary; the informal "if learning never hurts" is not the sharp condition. The sharp condition is aggregate (F4.2).
- F4.4 `procrastination_strict_hyps_satisfiable` PROVED: C s t = if s = 0 then 2t else t over ℤ, n = 2, t₀ = 1; code lengths ≥ 0 and monotone in history length; hhelp ∧ strict hold; eager total = 1, lazy total = 2. NOT VACUOUS.
- F4.5 `constant_predictor_earns_zero` PROVED: totalProgress (addCode 0 (fun _ _ => crossEntropy p q)) n = 0 for EVERY p q, no support hypothesis.
  => `expected_lifetime_reward_zero_at_truth` (c04.lean:395) is the q = p instance of "a constant compressor earns zero" (already the `example` at c04.lean:364); its hypothesis `hp` is unnecessary and the name's "at_truth" asserts nothing: a learner frozen on any WRONG model also earns 0. Grade: definitional. Repair: drop it, or state `constant_predictor_earns_zero`.
- F4.6 `hhelp_bounds_reward_fixed_init` PROVED: under hhelp, total ≤ Σ_{t<n} (ℓ 0 t - ℓ n t).
  `sandbagging_with_hhelp_false_for_fixed_init` PROVED: ¬ (∀ ℓinit ℓfinal n>0 B, ∃ ℓ with ℓ 0 = ℓinit, ℓ n = ℓfinal, hhelp, B < total).
  => `sandbagging_unbounded_with_hhelp` (c04.lean:194) and its docstring "so hhelp does not exclude it" hold ONLY because the initial compressor is existentially chosen. Pin the start and hhelp caps the reward at the hindsight gain (which is `procrastination`). The prober note "only a marginal-cost bound does [exclude sandbagging]" (c04_probe.md) is WRONG in the fixed-start reading. The theorem as stated says "a learner that starts arbitrarily badly has arbitrarily much to gain", which is not sandbagging.
- F4.7 `sandbagging_fixed_endpoints` PROVED: for n ≥ 2 and ANY fixed ℓinit, ℓfinal, B there is a trajectory from ℓinit to ℓfinal with total > B (no hhelp). `horizon_one_total_determined` PROVED: at n = 1 the total is ℓ 0 0 - ℓ 1 0, nothing to choose.
  => this is the statement the name "sandbagging" promises; it is strictly stronger than c04.lean:173 (which leaves the start free) and should replace it.
- F4.8 `compare_schedules` PROVED: for ANY two learners C, D with D 0 0 = C 0 0 and D n n = C n n: total(D) - total(C) = Σ_t (online marginal of D - online marginal of C).
  `worse_online_earns_more` PROVED: hence total(C) ≤ total(D) whenever D's online marginals dominate C's. `every_delay_earns_more` PROVED: for marginals antitone in the compressor index, EVERY delay σ (σ t ≤ t, σ 0 = 0, σ n = n) earns at least as much.
  The prober's `procrastination` re-derived as the instance D = lazySchedule C n (example compiles).
  => `procrastination` is not the strongest statement of its kind: the lazy schedule is one comparison learner among all those that predict worse online; the general fact needs only two scalar endpoint equalities and follows from instrument_00 applied twice. The separate "conservation law" adds nothing to instrument_00 (prober's own DISGUISE NOTE says so).

## F5. My kernel checks, file 2: probes/c04_skeptic_02.lean (= verbatim copy of c04.lean + namespace `SchmidhuberScope.C04.Skeptic2`)
Compiled 2026-10-05, exit 0, output probes/c04_skeptic_02.out; 7 added `#print axioms` lines = [propext, Classical.choice, Quot.sound]; `grep -c sorryAx` on the .out = 0.
Both skeptic files: first 427 lines byte-identical to c04.lean (head | diff -q); c04.lean itself untouched (mtime 2026-10-04 18:51).
- F5.1 `discount_reverses_for_every_gamma` PROVED: ∀ γ ∈ (0,1) ∃ n and a nonnegative ℝ-valued C satisfying hhelp with discounted lazy < discounted eager (one-switch learner, n from n·γ^n → 0).
  `discount_reverses_every_gamma_horizon_two` PROVED: ∀ γ < 1, already at n = 2, C s t = if s = 0 then 1 else 0 (pure model-cost drop; hhelp holds with equality; UNDISCOUNTED lazy = eager; any discount makes eager strictly better).
  => the prober's `discount_reverses_procrastination` (single γ = 1/4) is TRUE and understated. γ = 1 is a knife edge: the procrastination ordering holds for no γ < 1 uniformly over hhelp-learners.
- F5.2 `deferral_stops_paying` PROVED: ∀ γ < 1 ∃ J ∀ j ≥ J, ¬ (j + 1 < γ (j + 2)). The docstring sentence at c04.lean:284-285 was prose; now kernel-checked. CONFIRMS the prober.
- F5.3 `log_zero_trap` PROVED (hidden-hypothesis defect in `lifetime_reward_eq_regret`, c04.lean:375): q 0 = point mass on `true`, observed symbol `false` (probability 0 under q 0, true code length +∞), q 1 = uniform (full support). Lean's lifetime reward = -log 2 < 0. True compression progress is +∞.
  Cause: infoContent = -Real.log (prob) (ShannonEntropy.lean:152), Real.log 0 = 0, and the theorem carries no positivity hypothesis. The identity stays true; its reading as code lengths needs `∀ s i, 0 < (q s).prob (x i)`.
- F5.4 `expected_form_is_not_the_expectation_for_adaptive_learners` PROVED (name defect in `expected_lifetime_reward_eq_cumulative_redundancy`, c04.lean:381):
  (i) for EVERY fixed full-support predictor sequence q with q 0 = uniform on Bool, the prober's "expected lifetime reward" at horizon 1 is ≤ 0 (Gibbs, klDivD_nonneg);
  (ii) the ACTUAL expectation over x ~ uniform of the sample-path reward of the learner that starts at uniform and then puts 9/10 on the symbol it saw equals log(9/5);
  (iii) log(9/5) > 0.
  => the statement contains no expectation operator; it substitutes crossEntropy p (q s) for the per-symbol cost, which is the expectation only when q does not depend on the data. Every learning compressor depends on the data: the final model is scored IN-SAMPLE on the symbols it was trained on. Side observation, same witness: with zero model cost (M = fun _ => 0, as in all three FinDist ties) a memoriser of a FAIR COIN started at the exact truth collects positive expected reward. That is the noise-memorisation issue other candidates handle; here it means `expected_lifetime_reward_zero_at_truth` must not be read as "a learner at the truth earns nothing".
- F5.5 `procrastination_async` PROVED: under the paper's asynchronous convention (reward C t t - C (t+1) t, long-version eq. (6) per lit/formal_framework.md:75-76) procrastination still holds, as the synchronous theorem applied to D s t = C s (t - 1), with the shifted hypothesis. The result does NOT hinge on the indexing convention. Point in the candidate's favour.
- F5.6 Recompiled the fidelity agent's probes/c04_fidelity_mathlib_overlap.lean: exit 0, empty output (probes/c04_skeptic_overlap_recheck.out). CONFIRMED: the conservation law is `Finset.sum_range_sub` at g t = C 0 t - C t t plus `abel`.

## F6. Checks that found nothing wrong
- Vacuity: law and gap have no hypotheses. `procrastination` hypotheses inhabited (F4.4, prober's hhelp_witness). `procrastination_strict` inhabited only for n ≥ 2 (hhelp is an equality at t = 0); inhabited at n = 2 (F4.4).
- Type traps: no ℕ subtraction (R is an additive group; ℕ is not an instance). Log base irrelevant to the core (no logs). No empty-Fintype issue (FinDist forces nonempty, ShannonEntropy.lean:121). Classical.choice in the axiom lists comes from Mathlib's ℝ / Finset API; no decidability or computability claim is made.
- Quantifier order: sandbagging's witness depends on B, as an unboundedness claim should. Discount counter-model is ∃ C γ, matching "can reverse".
- Worst cases: R = PUnit (everything 0; strict version vacuous); n = 0 (0 = 0); n = 1 (lazy = eager identically); constant compressor (0 + 0 = 0); C independent of the history length (saving sum = 0; the law collapses to fixed-data telescoping Σ (g t - g (t+1)) = g 0 - g n, the case lit/prior_art.md:178-189 attributes to arXiv:2606.11417, UNFETCHED by me).
- Names: reward / hindsightGain / onlineSaving / lazySchedule / procrastination / procrastination_strict / discount_reverses_procrastination match their statements.
- I found NO false theorem in c04.lean.

## F7. Per-theorem grades
| theorem (c04.lean line) | grade | reason |
|---|---|---|
| progress_eq_prequential_sub_hindsight (39) | thin | instrument_00 over a group; Finset telescoping |
| reward_add_onlineSaving_eq_hindsightGain (47) | thin | add-and-subtract + telescoping; holds with C t (t+1) replaced by anything (F4.1); Mathlib one-liner (F5.6) |
| lazySchedule_total (60) | definitional | unfolds lazySchedule; one surviving term |
| procrastination_gap (80) | thin | the sharp form (hypothesis-free equality); instance D = lazy of compare_schedules (F4.8) |
| procrastination (120) | thin | sum_nonneg on its own hypothesis after the gap identity; hhelp sufficient not necessary (F4.2, F4.3); instance of worse_online_earns_more |
| procrastination_strict (128) | thin | sum_pos' likewise; non-vacuous for n ≥ 2 (F4.4) |
| totalProgress_addCode / ' (95, 159) | thin | instrument_00 on additive codes; comparator is the learner's own final model, so "regret" can be negative |
| addCode_marginal, lazySchedule_addCode, hhelp_addCode_iff (90, 105, 139) | definitional | unfolding lemmas |
| progress_le_of_marginalBound (146) | thin | sum_le_sum on instrument_00 |
| oracle_earns_zero (164) | conditional | hypotheses say each summand is 0, conclusion says the sum is 0 |
| sandbagging_unbounded (173) | thin | start is existentially free: says only "a bad enough start has unbounded gain"; the named claim is F4.7 |
| sandbagging_unbounded_with_hhelp (194) | thin | true as stated, docstring reading refuted for a fixed start (F4.6) |
| forget_relearn_net (215) | thin | direct count for a two-valued cost code |
| discounted_deferral_pays_iff (228) | thin | real algebra, no reward object |
| switch_reward, discountedProgress_switch (252, 271) | thin | computations for one learner family |
| discounted_switch_deferral_iff (286) | thin | exact iff, but for the constant-per-symbol-gain one-switch family only; the threshold's independence of (a, b) is special to that family |
| discount_reverses_procrastination (317) | content | genuine counter-model (witness-level); understated, true for every γ < 1 (F5.1) |
| hhelp_witness (331) | thin | non-vacuity control, does its job |
| procrastination_needs_hhelp (351) | content | genuine counter-model to the hypothesis-free statement; the NAME overstates: what is needed is Σ saving ≥ 0, not hhelp (F4.3) |
| lifetime_reward_eq_regret (375) | definitional | instance of totalProgress_addCode by simp; hidden positivity hypothesis (F5.3); "regret" misnamed |
| expected_lifetime_reward_eq_cumulative_redundancy (381) | thin | algebra + in-tree crossEntropy_eq_H_add_kl; not an expectation for data-dependent learners (F5.4) |
| expected_lifetime_reward_zero_at_truth (395) | definitional | constant compressor earns 0; holds for any constant q, hp unused (F4.5) |

## F8. Verdict
- recompiled: yes (F2). Axioms confirmed: only propext, Classical.choice, Quot.sound on all 24 prober lines and all 21 of mine.
- refuted: NO for the informal claim as given (law; procrastination under hhelp; strict version; discount can reverse). All four are kernel-true, non-vacuous, and say what their names say. Robust to the sync/async indexing convention (F5.5).
- Overall: SOUND BUT TRIVIAL. The whole candidate is one telescoping sum (Mathlib's Finset.sum_range_sub) and Finset.sum_nonneg, plus small counter-models. The value is the reading, not the mathematics. Two counter-models are the only items I grade as content.
- Defects found (none in the four headline statements):
  1. `expected_lifetime_reward_zero_at_truth`: definitional, unused hypothesis, name asserts nothing about truth (F4.5).
  2. `expected_lifetime_reward_eq_cumulative_redundancy`: "expected" is false for data-dependent learners (F5.4).
  3. `lifetime_reward_eq_regret`: log 0 = 0 gives the wrong sign when a model calls an observed symbol impossible (F5.3); "regret" misnamed.
  4. `sandbagging_unbounded_with_hhelp`: docstring and probe-report claim "hhelp does not exclude sandbagging" is false with the start pinned (F4.6); `sandbagging_unbounded` leaves the start free and so proves less than its name (repair F4.7).
  5. `procrastination_needs_hhelp`: name says hhelp is needed; it is not (F4.3).
  6. `oracle_earns_zero`: conditional form.
- Stronger statements, kernel-checked (candidates to land INSTEAD of the weaker ones): compare_schedules, worse_online_earns_more, every_delay_earns_more, procrastination_iff / _strict_iff, sandbagging_fixed_endpoints, discount_reverses_every_gamma_horizon_two, deferral_stops_paying.
- Modelling objection the Lean cannot see: `lazySchedule C n` reuses the SAME C, so lazy and eager learners are compared on one exogenous history. The paper's history includes the reward signals (principle 1, sicejl_48_21.txt:76-78 "store the entire raw history of actions and sensory observations including reward signals") and action-dependent observations, and its controller chooses actions, not the compressor's update times (principle 4, txt:63-74). So the theorem is about a passive observer with a free learning schedule; "procrastination is an exploit of Schmidhuber's objective" would be an over-reading. The fidelity report already says this (c04_fidelity.md); I concur.

## F9. Not checked by me
- arXiv:2606.11417 (fixed-data telescoping in Lean 4): UNFETCHED by me; I relied on lit/prior_art.md:178-189. Potential-based reward shaping as the folklore home of the identity: unchecked by anyone in this pass.
- Whether `hq` in the expected-form theorem can be weakened to absolute continuity (q i = 0 → p i = 0): pencil says yes under Lean's log conventions; UNCOMPILED.
- The long version's C_l(p, h) = l(p): the general-C theorems hold for any numbers, but whether eq. (3) and eq. (5) are jointly well-typed is the open point at lit/formal_framework.md:95; not examined.
- A stochastic (expected-reward) version of procrastination for data-dependent learners; a general-gain-profile version of the discount threshold (pencil: deferral from k to k+1 pays iff G(k) < γ G(k+1), G(k) = cumulative gain; UNCOMPILED).
- Interaction with c05 / c06 / c09 statements (overlap of the FinDist ties with the Bayesian-core candidates): not examined.

Files written by this run (all under probes/ or verdicts/): c04_skeptic_recompile2.out, c04_skeptic_01.lean / .out, c04_skeptic_02.lean / .out, c04_skeptic_overlap_recheck.out, and this checkpoint.
DONE
