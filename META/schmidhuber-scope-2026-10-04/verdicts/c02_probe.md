# c02 probe checkpoint (PROBER, 2026-10-04)

- M1 read in-tree deps. KolmogorovComplexity.lean: UniversalInterpreter, kolmogorovComplexity (Nat.find, junk 0),
  CanSimulate. MartinLofRandomness.lean: seqPrefix:153, bool_lists_length_finite:181, encodeBoolListAsBytes:307,
  K_bits:332, IsUniversal:371 (= surjectivity of eval, NOT computational universality),
  compressible_at_length_bounded:400, extendWithFalse:504, seqPrefix_extendWithFalse:508.
  K_le_of_eval / K_spec are NOT in-tree lemmas (grep: no hits) -> they stay as new helper lemmas.
- M2 c02.lean assembled from merged_03 (designer 03/04/07 + merger M), minus superseded Admissible forms and the
  procrastination block; getD witness replaced by in-tree extendWithFalse. Statement elaborates as sketched, no change.
- M3 counterexample search (all results are kernel-checked theorems in part P of the file):
  * degenerate U = rawInterp: budget_at_rawInterp, every admissible learner earns <= 0. True, not a refutation.
  * n = 0: bound half fine; attainment half needs hn (horizon_zero_forces_K_zero).
  * junk value Klen = 0 on unproducible strings: FOUND a third load-bearing hypothesis. Dropping hlossless
    breaks the bound at any U with K_U(hist) > c (budget_fails_without_lossless). Candidate text says
    "both hypotheses are load-bearing"; there are THREE.
  * the two designer mutants were only at U = rawInterp; generalised to arbitrary U
    (budget_fails_without_model_charge_at, budget_fails_without_rawFallback_at) + mutants_nonvacuous_universal.
- M4 compile: exit 0 on first run, 0 errors, 0 warnings, 0 sorry; 26 #print axioms, all
  [propext, Classical.choice, Quot.sound]. Output in probes/c02.out.
- Caveats recorded: IsUniversal is surjectivity only; exists_universal is by countability (no machine);
  tightness witness is horizon-dependent (procrastinator U n) and only for raw-fallback slack 1;
  intermediate model charges m s (0 < s < n) telescope away, so the theorem constrains only m 0 and m n;
  plain (not prefix) complexity in a length-lex numbering.
DONE
