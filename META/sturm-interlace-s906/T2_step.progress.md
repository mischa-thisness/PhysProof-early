# T2_step.lean — the per-level step

Baseline: T1 source re-pasted verbatim under the namespace line; recompiled clean
before anything was added (BASELINE_OK).

1. `eq_iff_even_iff_even` — parity helper: `m ≤ p`, `p ≤ m+1` ⟹ (`m = p` ↔ same parity).
   Tactic: `rw [Nat.even_iff, Nat.even_iff]; omega`.  omega handles the `↔` of two
   `% 2` facts directly, so no `Nat.even_add_one` case-bash was needed.
2. `flagB_eq_true_iff_of_ne_zero` — for nonzero `a b : ℚ`, `flagB a b = true ↔ ¬((0<a) ↔ (0<b))`.
   Tactics: `rw [flagB_iff]`, then `mul_neg_iff` + `linarith` forward;
   `lt_or_gt_of_ne` four-way case bash + `mul_neg_of_neg_of_pos` /
   `mul_neg_of_pos_of_neg` / `iff_of_true` / `iff_of_false` backward.
   The `(a == 0 && b != 0)` disjunct dies on `absurd h0 ha`.
3. `flagB_eq_count_step` — THE PER-LEVEL STEP.  ADDITIVE form (as the brief's default).
   Tactics: two `minor_pos_iff_even` instantiations at `⟨k,_⟩` and `⟨k+1,_⟩`,
   `blockCount_interlace` destructured, `by_cases` on the flag,
   `if_pos`/`if_neg`, then `omega` on each branch.
   Compiled on the FIRST attempt; no `convert`, no `congr`, no cast juggling.
4. `leadingMinorSeq_zero` — the 0-th minor is `1` (`dif_pos`), so `hminors`
   (which constrains only indices >= 1) covers the k = 0 step for free.
5. `flagB_eq_count_step_of_hminors` — the step in `hminors` shape, ready for the
   telescope.  Tactic: `refine flagB_eq_count_step ...` + `Nat.eq_zero_or_pos`.
6. `blockCount_mono` — monotone in the threshold.  `Finset.card_le_card` + `linarith`.

VERIFICATION
 - `#print axioms` on all 6: {propext, Classical.choice, Quot.sound}.  0 sorry tokens.
 - T2_use_probe.lean: telescopes diag(3,5) at t=4 from determinants ALONE,
   exercising BOTH flag branches (flagB 1 (-1) = true; flagB (-1) (-1) = false),
   concluding exactly one eigenvalue below 4.  Clean axioms.
 - T2_negcontrol_A/B.lean: increment mutated to 2, and polarity flipped — both FAIL.
 - T2_negcontrol_CD_refuted.lean: kernel REFUTATIONS of both helpers with a
   hypothesis dropped.
 - T2_hyp_necessity.lean: kernel REFUTATION of the whole step statement with BOTH
   nonvanishing hypotheses dropped (A = diag(1,0), t = 1).  Clean axioms.
