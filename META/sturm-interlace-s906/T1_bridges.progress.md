# T1_bridges — progress

- `lead_symm` — symmetry passes to the leading block. `intro i j; exact hA _ _`.
- `blockHerm` — complexified real leading block is Hermitian. Direct term:
  `isHermitian_of_symm (lead A k hk) (lead_symm A hA k hk)`.
- `blockCount` (def) — `(univ.filter (fun i : Fin k => (blockHerm ...).eigenvalues i < t)).card`,
  threshold `t : ℝ` (GENERALISED from the brief's `t : ℚ`).
- `blockHerm_submatrix_eigenvalues` — **`rfl`**. The main engineering risk evaporated:
  `(blockHerm A hA (k+1) hk).submatrix Fin.castSucc` and `blockHerm A hA k _` have
  definitionally equal underlying matrices, so definitional proof irrelevance makes the
  two eigenvalue families literally the same term. No `congr`, no `Subsingleton.elim`.
- (1) `blockCount_interlace` — `countLt_interlace (blockHerm ...) t` then
  `rw [blockHerm_submatrix_eigenvalues]`, `exact h`.
- (2) `blockCount_zero` — `simp [blockCount]`.
- (3) `blockCount_n` — **`rfl`**. `leadR H.entries n le_rfl` is defeq to `H.toRealMatrix`
  (Fin.castLE le_rfl is defeq to id by structure eta + proof irrelevance).
- `leadPoly_roots` — `Polynomial.roots_C_mul` (the `(-1)^k` factor is a unit, roots unchanged)
  then `roots_charpoly_real_of_isHermitian`.
- `card_leadPoly_roots_lt` — `leadPoly_roots` + `card_filter_map_eq` + `rfl`.
- `leadPoly_roots_card` — `leadPoly_roots` + `Multiset.card_map` + `leadPoly_natDegree`.
- (4) `leadPoly_eval_pos_iff_even` — `eval_mul_neg_one_pow_card_lt_pos` at `p = leadPoly A k hk`,
  then `rcases Nat.even_or_odd`; even branch `Even.neg_one_pow`+`mul_one`, odd branch
  `Odd.neg_one_pow` + `nlinarith` + `Nat.not_even_iff_odd`.
- (5) `minor_ne_zero_iff` — `← leadingMinorSeq_eq_leadPoly_eval` + `exact_mod_cast` both ways.
- (6, bonus) `minor_pos_iff_even` — the ℚ-side form: `0 < leadingMinorSeq (A - t*1) k ↔ Even (blockCount ...)`.
  `exact_mod_cast Iff.rfl` for the cast, then `leadingMinorSeq_eq_leadPoly_eval` + (4).

13 declarations, 0 sorry, axioms = {propext, Classical.choice, Quot.sound} only.

## Negative controls (T1_negcontrol_{A,B,C,D}.lean) — all four FAIL to compile
- A: `Even` -> `Odd` in the sign law.
- B: drop the `+ 1` slack on the right half of interlacing.
- C: `blockCount_zero = 1`.
- D: drop the nonvanishing hypothesis `ht` from the sign law.

## Use probe (T1_use_probe.lean) — compiles, clean axioms
`Adiag = diag(3,5)` over ℚ. Determinants only; no eigenvalue is ever named.
- `evalp1/evalp2` at t=4: p_1(4) = -1, p_2(4) = -1 (det_fin_one / det_fin_two).
- `blockCount_one_eq_one`, `blockCount_two_eq_one` = 1 — the ODD branch: exactly one
  eigenvalue of diag(3,5) below 4, forced by sign law + interlacing.
- `evalp1_six/evalp2_six`, `blockCount_two_at_six` = 2 — the EVEN branch (p_2(6) = 3 > 0).
- `blockCount_two_differs` — the count genuinely moves with the threshold.
- `use_blockCount_n` — (3) fires on a real `RatHermitian` with no `rfl` at the call site.
- `use_minor_ne_zero` — (5) fires, transporting a rational determinant fact.
- `blockCount_inline_form` — `rfl`: the brief's inline spelling
  `(isHermitian_of_symm (lead A k hk) _).eigenvalues` IS `blockCount`'s family.
- Mutant `blockCount_two_eq_one = 2` (T1_use_mutant.lean) FAILS to compile.
