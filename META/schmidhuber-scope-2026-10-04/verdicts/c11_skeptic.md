# c11 skeptic checkpoint (2026-10-04)

Role: mathematical skeptic for c11. Target file: META/schmidhuber-scope-2026-10-04/probes/c11.lean (423 lines, read in full).

## 1. Recompile (reproduced)
- Command: `timeout 300 lake env lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false probes/c11.lean`; exit 0, 2.9 s wall, no error/warning lines.
- Output saved: probes/c11_skeptic_recompile.out. 18 `#print axioms` lines, every one `[propext, Classical.choice, Quot.sound]`. No sorryAx, no project axiom.
- `grep -n "sorry\|native_decide\|axiom "` on c11.lean: no hits. sha256 of the file I checked: 40bf1a68cf091404d799a9759ab7a30aae0143c85df09eabfa6a8730b7569b28.
- Prober status "proved" + axiom claim: REPRODUCED.


# Second skeptic run (2026-10-05), continuing the file above

## 1'. Recompile (re-done by me)
- Same command, exit 0, output probes/c11_skeptic_recompile2.out: 18 `#print axioms` lines, all `[propext, Classical.choice, Quot.sound]`, no other output. grep for sorry / native_decide / ^axiom / admit in c11.lean: no hits. sha256 unchanged (40bf1a68...). Predecessor's section 1 RE-VERIFIED.

## 2. No Lean statement in c11.lean is false
- Hand checks n=0,1 of dark_total; t=0,1 of darkReward_le; all consistent. I found no false statement.
- Vacuity: Part 1 theorems have no hypotheses. joke_budget's hypotheses are satisfiable with a strict descent (c11.lean:335, compiled) but only with m = 0, c = 0 and non-universal one-program machines `onlyAt` (c11.lean:310). `UniversalInterpreter` is a bare `eval : N -> Option (List UInt8)` (PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean:159-162): nothing in joke_budget makes U universal. Satisfiability with a genuinely universal U and m > 0: NOT CHECKED.

## 3. STRONGEST OBJECTION: the dark-room "boredom is a rate, not a zero" is an artefact of two conventions the paper does not use. Kernel-checked in probes/c11_skeptic_objections.lean (exit 0, 6 theorems, axioms = the standard three; output probes/c11_skeptic_objections.out). Lines 1-148 of that file are a verbatim copy of c11.lean; my theorems follow.
- (B) `dark_integer_bits_zero (t) (ht : 3 <= t) : ceil(darkCode t (t+1) / log 2) = 2 /\ ceil(darkCode (t+1) (t+1) / log 2) = 2`. In WHOLE BITS (the paper speaks of "the number of bits", paper txt lines 101, 106, 123, 136) both the old-compressor and new-compressor code of the dark history are 2 bits from step 3 on, so the reward is exactly 0 for all t >= 3. Hand arithmetic for t = 0,1,2 (uncompiled): rewards 0, 1, 1 bits. Lifetime total in whole bits = 2, not log(n+1). The paper's sentence "does not allow for further compression progress" is then literally TRUE for this learner after 3 steps.
- (A) `dark_two_part_net_neg (t) : darkReward t - (log(t+2) - log(t+1)) < 0`. If the learner is charged log(s+1) nats for its own state s (the count), the charge grows by exactly lapLoss t at step t, which strictly exceeds darkReward t: NET progress is negative at every step. `dark_two_part_total`: total reward minus log(n+1) equals -n*lapLoss n, in [-1, 0]. So dark_total_bracket's own upper bound log(n+1) IS the description length of the counter; the "unbounded" reward is the learner being paid for bits it stores in its own uncharged parameter. The 2010 version defines C_l as bits for predictor + bits for deviations (lit/formal_framework.md:230-234), and the SAME probe file charges the model (`m s`) in joke_budget (c11.lean:295-301). The two halves of c11 use opposite conventions. Caveat (honest): log(s+1) is not itself a Kraft-valid code length for N; any valid prefix code for the count has larger total, which makes the net more negative on average, but per-step sign for an arbitrary valid code was NOT CHECKED.
- (C) `laplace_joke_integer_bits (t) : ceil(lapLoss t / log 2) = 1`. The "always funny" joke has code length exactly 1 whole bit at every retelling: zero whole-bit progress always. Consistent with the file's own integer/real thesis, but the name `laplace_joke_always_funny` asserts funniness only under real-valued lengths.
- Net: Part 3-4 of the probe prove that integer vs real is the whole story; Part 1 then presents a real-valued, uncharged-model result as a correction to the paper without saying it dies under both repairs. The design note (merged.md:549-552) discloses only the adaptive-view dependence and "fails only as an exact statement"; under whole bits it does not even fail as an exact statement.

## 4. Other findings
- (D) `darkReward_ge (t) : (t+1)/(t+2)^2 <= darkReward t` (compiled). The 1/(t+3) upper bound has a matching lower bound; shipping only the upper half is not the strongest statement.
- (E) `count_floor_end_only` (compiled): the count law with a floor needs the floor inequality only at the end time n. joke_budget asks `hprod` and `hcharged` for ALL s and ALL outputs x, but its proof uses them only at s = n and x = D (c11.lean:303). Unnecessarily strong hypotheses; also the K-floor is one `omega` step after card_strict_descents_add_le. Depth = well-foundedness of N plus one inequality (the design admits this, merged.md:552).
- nat_code_eventually_constant is Mathlib's `WellFoundedGT.monotone_chain_condition'` on the order dual (fidelity agent's compiled file probes/c11_fidelity_mathlib_overlap.lean:4-14; I read it, did not recompile it). real_code_progress_tendsto_zero is `tendsto_atTop_ciInf` minus its shift (same file :15-18).
- Nat subtraction in nat_code_eventually_constant: `L t - L (t+1) = 0` in N only says L t <= L (t+1); it is the right statement only because of Antitone. The file's own `clipped_progress_unbounded` shows the truncation. Not a defect, but state it as `L (t+1) = L t`.
- Scope: Part 1 is ONE learner (Laplace, binary, all-zeros stream, frozen plug-in code) with `darkCode` defined by formula `t * lapLoss s`; no theorem ties darkCode to a sum of infoContent over a history (prober admits, c11_probe.md item 5). "darkReward" is a name for an explicit real sequence.
- infoContent_laplaceCoin_false / lapLoss_eq_infoContent: unfold + log_inv; definitional glue.
- dark_total_lifetime_lt_22: true; "one observation per second" is the prober's reading.
- Literature / novelty: unfetched by me.

## 5. Grades
content (modest): darkReward_le, dark_total_bracket. thin: darkReward_pos, dark_total, dark_total_unbounded, dark_total_lifetime_lt_22, card_strict_descents_add_le, nat_code_eventually_constant, joke_budget, joke_budget_nonvacuous_tight, laplace_joke_always_funny, laplace_joke_budget, real_code_progress_tendsto_zero, real_code_not_eventually_constant, clipped_progress_unbounded, card_strict_descents_needs_antitone. definitional: infoContent_laplaceCoin_false, lapLoss_eq_infoContent.

## 6. Verdict
mixed. Every Lean statement kernel-checks and none is false; refuted = the INFORMAL headline ("boredom is a rate, not a zero" as a correction of the paper), which reverses under whole-bit code lengths (reward 0 from step 3) and under a charged model (net negative every step). Repair: ship the dark room as a three-convention table (real uncharged: log n; whole bits: 2 bits total then 0; two-part: in [-1,0]) with darkReward_ge added, rename laplace_joke_always_funny to say "real-valued", weaken joke_budget's hypotheses to the end time, and label the joke laws as well-foundedness of N.
DONE
