# T3 assembly — progress

- `prefixChanges_eq_blockCount` (the telescope, induction on k) — CLOSED.
  Tactics: `intro k; induction k with | zero => rw [prefixChanges_zero, blockCount_zero]
  | succ k ih => rw [prefixChanges_succ, ih (by omega), flagB_eq_count_step_of_hminors ...]`.
  First attempt. Proof irrelevance absorbed every `hk`/`by omega` mismatch; `rw` closed
  the `if`-terms by rfl.
- `blockEigenvalue_ne_of_leadPoly_ne_zero` — CLOSED.
  Tactics: `rw [leadPoly_roots, Multiset.mem_map]; exact ⟨j, by simp, hj⟩` then
  `Polynomial.mem_roots'.mp`. First attempt.
- `countEigsBelow_eq_spectrum_count_proved` (THE AXIOM'S STATEMENT) — CLOSED.
  Tactics: `rcases Nat.eq_zero_or_pos n` for the n=0 vacuity, then a 4-step `calc`:
  `countEigsBelow_eq_prefixChanges` / `prefixChanges_eq_blockCount` / `blockCount_n` /
  `(card_filter_le_eq_of_ne ...).symm`. First attempt.
- `countEigsBelow_eq_spectrum_count_proved'` (the axiom's EXACT binders, instance
  binders included) — CLOSED. Needed `Subsingleton.elim` on BOTH `DecidableEq (Fin n)`
  and `Fintype (Fin n)` plus two `subst`s: with a shadowing `[DecidableEq (Fin n)]`
  binder, `Matrix.one` (hence `t • 1`) is a DIFFERENT term than with the canonical
  instance. Second attempt; the first was an application type mismatch.
- `diag12` + `hminors_diag12` + `hminors_diag12'` — CLOSED.
  Tactics: `interval_cases kv` then `rw [leadingMinorSeq, dif_neg (by simp),
  Matrix.det_fin_one]; simp [Fin.castLE]` (k=1) and `Matrix.det_fin_two` +
  `norm_num [Fin.castLE]` (k=2). First attempt.
- `leadingMinorSeq_diag12_eq` — CLOSED (minor sequence = (1,1,2)).
- `diag12_countEigsBelow_zero` — CLOSED.
  Tactics: `rw [countEigsBelow_eq_prefixChanges, leadingMinorSeq_diag12_eq,
  prefixChanges_succ, prefixChanges_succ, prefixChanges_zero]; norm_num [flagB]`.
- `diag12_jacobi` — CLOSED (term mode: the theorem at the witness).
- `diag12_no_eigenvalue_le_zero` — CLOSED. The witness cashed out as a spectral fact:
  diag(1,2) has no eigenvalue at or below 0, from two determinants alone.
- `sturmH3` + `jacobi_needs_hminors` — CLOSED. KERNEL REFUTATION of the
  hypothesis-free form, via the public `no_eigenvalue_labelling_matches_countEigsBelow`
  applied to a local copy of the s802/s903 countermodel matrix.

TOTAL: 11 new declarations (9 theorems + 2 defs), 0 sorry, closure exactly
{propext, Classical.choice, Quot.sound}. `assert_no_sorry` + `assert_pure_kernel`
pass on all 9 theorems (T3_gatecheck.lean).
- `prefixChanges_eq_blockCount_of_le` (the telescope with the hypothesis truncated at `k`,
  which is what the brief specified) — CLOSED, added after the fact as an ADDITIVE lemma
  so the already-consumed `prefixChanges_eq_blockCount` statement stays stable.
  Tactics: same induction, but feeding `flagB_eq_count_step` (not `_of_hminors`) with
  `h0`/`h1` derived from the truncated hypothesis, `k = 0` handled by
  `leadingMinorSeq_zero`. Second attempt: `omega` cannot reduce `Fin.val ⟨k, _⟩` to `k`,
  so the `≤ k + 1` side goal needs `Nat.le_succ k` in term form, not `by omega`.

NEGATIVE CONTROLS (all must fail to compile, and all do):
  T3_negcontrol_A  telescope conclusion `+ 1`                — unsolved goals
  T3_negcontrol_B  headline conclusion `+ 1`                 — unsolved goals
  T3_negcontrol_C  `diag12_countEigsBelow_zero = 1`          — unsolved goals
  T3_negcontrol_D  spectral fact polarity flipped            — type mismatch
  T3_negcontrol_E  truncated hypothesis one step too early   — application type mismatch
KERNEL REFUTATION (stronger than a failed compile): `jacobi_needs_hminors`.
GATES: T3_gatecheck.lean — assert_no_sorry + assert_pure_kernel on all 12 theorems.
AXIOMS: T3_axcheck.lean — all 14 declarations, closure {propext, Classical.choice,
Quot.sound}; `sturmH3` is {propext, Quot.sound}.
