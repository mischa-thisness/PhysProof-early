# c10 probe (prober) — 2026-10-04

File: META/schmidhuber-scope-2026-10-04/probes/c10.lean (570 lines, 0 sorry); output: probes/c10.out.
Compile: `lake env lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false`, exit 0, ~2 s, 2 iterations
(first failed only on dot-notation `h.toBits`, since `CanSimulate.toBits` lives in the probe namespace).

## Milestone 1 — statements elaborate, as sketched
All eight sketched statements stand verbatim (namespace SchmidhuberScope.C10). Reused in-tree:
UniversalInterpreter, kolmogorovComplexity (KolmogorovComplexity.lean:159-181), CanSimulate (:345),
kolmogorov_simulate_le (:356), IsUniversal (MartinLofRandomness.lean:371).
New definitions: bitLen, Klen, CanSimulateBits (c02 bit layer, duplicated here), petInterp, trajInterp,
obsA, obsB, bitA, bitB.

## Milestone 2 — counterexample search
- Nodup necessary: `ranking_fails_with_duplicate` (kernel-checked): for xs = [x, x] NO interpreter has K = i.
- xs = [] : vacuous-but-harmless (V = U shifted by 0).
- hx / hy (producibility) in BOTH stability lemmas are REDUNDANT, not load-bearing: the gap forces
  K_U y > 0 hence y producible, and mutual simulation makes the ranges equal. Proved hypothesis-free:
  `order_observer_free_outside_band_strong`, `beauty_order_stable_beyond_sim_const_strong`.
  (The candidate's self_check said "producibility hypotheses guard K's else-branch" — they are not needed.)
- Bit-level stability had NO non-vacuity witness in the designer files: on obsA/obsB the bit gap is
  Klen [1] = 1 vs Klen [2] = bitLen 5 = 2, so 1+1+1 < 2 fails. Added bitA/bitB (far program at 62,
  bitLen 5) and `bit_order_agrees_outside_band_witness`.
- No refutation of any sketched statement found.

## Milestone 3 — proved (all 18 `#print axioms` = [propext, Classical.choice, Quot.sound])
Sketched: any_finite_beauty_ranking_realizable, beauty_order_not_determined_by_data,
any_codeLength_trajectory_realizable, beauty_order_stable_beyond_sim_const,
order_observer_free_outside_band, K_eq_of_least, order_reverses_inside_band,
order_agrees_outside_band_witness; plus exists_universal (hU inhabited).
Prober additions: the two `_strong` lemmas; ranking_fails_with_duplicate;
canSimulate_petInterp_iff; any_finite_beauty_ranking_realizable_banded;
any_codeLength_trajectory_realizable_banded; trajectory_bounded_of_uniform_sim;
bit_order_reverses_inside_band; bit_order_agrees_outside_band_witness.

## Milestone 4 — corrections to the candidate text
- The merger's UNCOMPILED remark "the reverse simulation constant of a pet machine equals the largest
  K_U of a pet" is NOT exact. Kernel-checked: CanSimulate U (petInterp U xs) c  <->  for all i,
  K_U xs[i] <= i + c  (`canSimulate_petInterp_iff`). Least constant = max_i (K_U xs[i] - i); max K_U is
  sufficient, not necessary.
- any_codeLength_trajectory_realizable as sketched says nothing about simulation. Banded version:
  V t simulates U at l t + 1 and U simulates V t at K_U D. The forward constant grows with the
  trajectory; with a UNIFORM constant c the trajectory is bounded by K_U D + c
  (`trajectory_bounded_of_uniform_sim`, one line from in-tree kolmogorov_simulate_le). So "any
  trajectory" is bought with an unbounded band — the informal statement should say so.
- "universal" here is the in-tree IsUniversal = surjectivity of eval, NOT universality in the
  Turing sense; exists_universal's witness is a non-computable-in-general enumeration. The word
  "universal observer" in the informal statement overstates.
- Ranking/trajectory are index units; the bit-unit corollary is only Klen V xs[i] = bitLen i
  (weakly monotone, ties) — not compiled.

Not checked: whether c02's file defines bitLen/Klen identically (I copied design_algorithmic_core_05's part A).
DONE
