# c16 prober checkpoint (2026-10-04)

## M1 independent re-derivation of the data (Python, read-only; before any Lean)
- .proof-kind-history.jsonl WORKING TREE: 333 rows, 329 integer-session rows 576..913, 4 Mac rows (902m..905m at file indices 320,322,324,326).
  Integer rows: 328 steps = 308 zero / 13 positive / 7 negative; |step|>=8: (648,-15),(664,-131),(798,-14),(888,-20),(902,-8); sum -188; max gain +5 (at 909); also a -5 at 839. CONFIRMS candidate.
- NEW: the session-913 row is NOT in HEAD fa82c1040. `git show fa82c1040:.proof-kind-history.jsonl` has 332 rows ending at session 912 (and the 912 row's date differs from the working tree's). "328-step record at HEAD" is wrong: at HEAD it is 327 steps = 307 / 13 / 7. The candidate's 329-value list is the uncommitted working-tree file.
- NEW: integer session ids are NOT contiguous: 8 gaps (647, 652, 669, 689, 712, 773, 842 missing; 907 and 908 missing). "step" = consecutive recorded rows, not consecutive sessions.
- NEW (staleness confound): 44 of 328 steps join rows with the IDENTICAL `date` stamp (the summary was not regenerated between them); 43 of those are zero steps, 1 is non-zero. 285 distinct stamps on 329 rows.
- All-rows (Mac interleaved) census 304 / 17 / 11 with four +8 steps: CONFIRMS the merger's seat-filter finding.
- Axiom base: re-derived independently from `carriers` keys of .axiom-closure-census.json at the 16 commits + working tree: [199,200,200,200,200,200,200,198,198,196,196,184,184,183,183,183,182]; pure [16523,...,20028]. CONFIRMS the candidate's two lists exactly.
- NEW: the "axiom base" is NOT a count of declared axioms. It splits as native_decide auxiliary axioms [42 x11, 34 x6] + declared [157,158 x6,156,156,154,154,150,150,149,149,149,148]. The "largest drop -12" is -8 native_decide auxiliaries and -4 declared (13 keys removed, 1 added: freeScalarField_poincareRep_domain_axiom).
- NEW: the working-tree census (generated 2026-09-29T16:44:14Z) is STALE relative to HEAD (committed 17:34:04Z): it still lists PhysProof.stones_theorem_bijection_nontrivial_axiom (2 carriers), which the s913 commit title says was retired. The one key that left between 93871365e and the working tree is mathlib_debt_spectralMeasure_vanishes_off_spectrum. So 182 is not the HEAD value; a fresh census would presumably read 181 (NOT measured: no make targets allowed).
- Timing of the 911-913 pairing: headline rows stamped 09-26T00:28 / 09-26T01:39 / 09-29T16:21; census points 09-25T23:54, 09-26T00:21, 09-26T01:23, 09-29T16:44. Three rows against four points; the 183->182 drop lies between the 912 and 913 rows.

## M2 statement elaborates + proved (probes/c16.lean, 364 lines incl. data; the 2 "sorry" substrings are the word sorryAx in comments; output probes/c16.out)
- First compile: exit 0, 0 errors, 0 warnings, 0 sorry, ~7 s. 21 theorems, every #print axioms within {propext, Classical.choice, Quot.sound}.
- Candidate statements kept verbatim and proved: reward_sign_census (plus length 328), headline_large_moves_all_negative, two_observers_disagree_911_913 (plus the session ids), two_pin_sign_split, axiom_base_census.
- Mutation control: three planted wrong literals (308->309, 5->6 large moves, last-window count 1->5) each produce a compile error (4 error lines from the 3 mutants; mutant file deleted), so `decide +kernel` is load-bearing on these lists.

## M3 counterexample / hidden-constraint search, kept as kernel-checked theorems
- headline_large_moves_fails_without_seat_filter: on all 333 rows "no gain exceeds 5" is FALSE (four +8 steps; 304/17/11). seat_filter_is_four_deletions proves the integer series is the all-rows series minus file indices 320,322,324,326.
- reward_sign_census_at_head: the committed file gives 327 steps, 307/13/7.
- series_shape: 8 non-contiguous session-id steps.
- axiom_base_largest_drop_is_mostly_native: -12 = -8 native_decide auxiliaries + -4 declared; native moves on no other step; declared net -9 of the -17.
- P3_refuted_in_sample: "the axiom base does not rise" is already false on the historical series (+1 at step 0).

## M4 pre-registration, against the in-tree scaffold
- P1 stated with in-tree Measurement / consistentWith / Set.Icc 5 50; P1_iff : P1 k <-> 5 <= k <= 50 (satisfiable and violable).
- A REAL TestablePrediction instance (SelfRewardSparsityRetrodiction: same band, last 50 recorded steps) with retrodiction_not_consistent PROVED: 1 positive step in the last 50. P1_base_rate: 23 of 279 historical 50-step windows meet the band, max 5.
- The forward-looking instance `SelfRewardSparsityExperiment` with measurement physproof_positive_steps_next50 is NOT in the file: OPEN, no data exist. P2 only shown satisfiable/violable; its in-sample status not checked (no paired genuine readings at census commits).
- P4 holds vacuously if no large step occurs (P4 [554,554,554] proved); P4 fails on the reversed all-rows series.

## Not checked
- Causes of the -15, -14, -8 steps. Whether a fresh census at HEAD reads 181. Whether any axiom_discharged record cites the retired axioms. `.proof-kind-history.jsonl` rows against the commits that produced them.
DONE
