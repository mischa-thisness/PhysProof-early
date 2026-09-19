# S9_audit — adversarial verification of the interlacing build (s906)

Written by the VERIFYING agent. Nothing below was taken on any building agent's word.

## 1. Independent recompile
All five claimed files produce EMPTY output under
`timeout 300 lake env lean -DmaxHeartbeats=500000 META/sturm-interlace-s906/<f>.lean`:
S3_eigenbasis, S6_padding, S7_gap, S8_inertia, S9_interlace.  5/5 green.

## 2. Honesty scan (whole directory, not just the five)
`sorry` 0 · `admit` 0 · `native_decide` 0 · `decide` 0 · `axiom` declarations 0.
Sole grep hit is the string "sorry-free" inside a S7_gap.lean docstring.
All five files import exactly one module (FiniteDimSpectral); none pulls in
`PhysProof.Axioms.MathLibDebt`.

## 3. #print axioms (S9_audit.lean)
countLt_interlace, countLt_interlace_le, countLt_interlace_le_succ,
finrank_le_countLt_of_isNegSubspace, exists_isNegSubspace_finrank_eq_countLt,
finrank_inf_ker_last, quadForm_padLin, decisive_instantiation
  -> ALL exactly [propext, Classical.choice, Quot.sound].  No sorryAx.

## 4. Statement audit — the theorem is the real thing
- Hypotheses are exactly `(hM : M.IsHermitian) (t : ℝ)`.  No nondegeneracy, no
  distinctness, no "t is not an eigenvalue", no tridiagonality, no pos-definiteness.
- `hM.submatrix Fin.castSucc` is `(M.submatrix Fin.castSucc Fin.castSucc).IsHermitian`
  with `Fin.castSucc : Fin k -> Fin (k+1)`: the LEADING principal k x k block.
- Example (A) restates the theorem with `(Finset.univ : Finset (Fin k))` and
  `(Finset.univ : Finset (Fin (k+1)))` written out, and closes it by
  `countLt_interlace hM t`.  The two counts are therefore over DIFFERENT index types
  and DIFFERENT matrices -- not the same matrix compared with itself.
- Both inequalities are present; the conclusion is a conjunction of two `Nat` `<=`,
  not a tautology.
- `quadForm M x = re (inner C x (toEuclideanLin M x))` is the genuine Hermitian form;
  `IsNegSubspace M t W = forall x in W, x != 0 -> quadForm M x < t * ||x||^2`.
  Not vacuous: Lemma A would be FALSE if `IsNegSubspace` held of every subspace
  (take W = top, t small), and Lemma B exhibits a W of exactly the claimed dimension.

## 5. DECISIVE non-vacuity test (concrete matrix, both counts computed)
`eigenvalues_of_eq_one` -- proved via `spectrum.one_eq` +
`spectrum_real_eq_range_eigenvalues`, a route that touches NONE of the build's
machinery -- pins every eigenvalue of the identity to 1.  This also proves
`Matrix.IsHermitian.eigenvalues` is the genuine spectral function here, not a stub.
`submatrix_one_castSucc` : leading k x k block of the identity is the identity.

M = 1 of size 2x2, t = 2:
  parent_count_two : #{i : Fin 2 | lambda_i < 2} = 2
  sub_count_one    : #{i : Fin 1 | lambda_i < 2} = 1
  decisive_instantiation : rewriting BOTH counts in `countLt_interlace ... 2`
    yields exactly `1 <= 2 AND 2 <= 1 + 1`.  GREEN.
  -> the counts are genuinely DIFFERENT numbers, and the right half is attained
     with EQUALITY, so the `+ 1` cannot be reduced.  The statement is sharp.
Second regime, t = 0: both counts 0, gap 0 (`decisive_instantiation_gap_zero`). GREEN.

## 6. Negative controls re-run by me (all six genuinely RED)
S9_mutant_plus0 (+1 -> +0)        omega, explicit counterexample   RED
S9_negcontrol_A (+1 -> +0)        omega, SAME mutation as above    RED (duplicate)
S9_negcontrol_B (left half flip)  omega                            RED
S9_negcontrol_C (le_rfl)          type mismatch (elaboration only) RED
S8_negcontrol_A (filter flip)     omega                            RED
S8_negcontrol_B (sum_le_sum)      stuck typeclass (elab only)      RED
Checked by md5/diff that S9_mutant_plus0 is a real one-character mutation of
S9_interlace.lean (identical byte count is `1`->`0`, not a copied file).

## 7. Findings (no mathematical defect; scope/process only)
- S7_gap.lean contributes NOTHING to the headline theorem (0 references from S9).
- 2 of 6 negative controls fail for elaboration reasons, not mathematical ones.
- S9_negcontrol_A duplicates S9_mutant_plus0: 2 distinct S9 mutations, not 3.
- `countLt_interlace` does NOT by itself retire `countEigsBelow_eq_spectrum_count`:
  that axiom is over `RatHermitian` (Q entries, t : Q), counts `<= t`, and carries an
  `hminors` hypothesis; this theorem is over C and counts `< t`.
- S9_interlace.lean duplicates the S3/S6/S8 bodies verbatim rather than importing them.
