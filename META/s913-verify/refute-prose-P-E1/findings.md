# findings — refute-prose-P-E1 (adversarial re-check of prose finding P-E1)

Verified at HEAD 45a20ce86 (s913 landing commit 000be0c94 is an ancestor; neither
SpectralMeasure.lean nor BorelGradeUnbounded.lean changed between 000be0c94 and HEAD:
`git diff 000be0c94 HEAD --stat` on both files is empty). No tracked file edited.

## P-E1-R1 — NOT REFUTED: the docstring is stale; the s913 leaf closes what it calls open

Severity: high (stale-prose; the sentence asserts an open item that is kernel-closed).

Evidence:
- `SpectralMeasure.lean:3908-3910` reads verbatim (re-read at HEAD):
  "Still open in `U4`: closedness and self-adjointness of this operator, and the restatement
  of `PVMRepresents` over it (done s902 as `PVMRepresentsBorel`; the original deleted
  s905). Charter Layer 1. -/"
- `git diff 000be0c94^ 000be0c94 --stat -- SpectralMeasure.lean` is EMPTY: s913 did not
  touch this docstring.
- `BorelGradeUnbounded.lean:832` `pvmUnbOperator_isSelfAdjoint (E) (f) (hf) (hreal : ∀ t,
  conj (f t) = f t) : (pvmUnbOperator E f hf).IsSelfAdjoint`, body = rw
  `pvmUnbOperator_eq_unbOperatorB` (line 808) + `unbOperatorB_isSelfAdjoint`.
- `BorelGradeUnbounded.lean:1183` `assert_pure_kernel ...pvmUnbOperator_isSelfAdjoint` (the
  finding cited :1183 correctly; :1137 also carries `assert_no_sorry` for it).
- Kernel-checked (probe `lensPE1_01_selfadjoint_kernel.lean`, rc=0, no sorry warnings):
  `#print axioms` = [propext, Classical.choice, Quot.sound] for each of
  `pvmUnbOperator_isSelfAdjoint`, `pvmUnbOperator_eq_unbOperatorB`,
  `BorelPVM.unbOperatorB_isSelfAdjoint`, `pvmRepresentsC_iff_pvmRepresentsBorel`.
- Closedness: kernel-checked in the same probe as `lensPE1_pvmUnbOperator_isClosed`
  (`(pvmUnbOperator E f hf).IsClosed` for real f) := `(pvmUnbOperator_isSelfAdjoint ...).isClosed`,
  using `UnboundedOperator.IsSelfAdjoint.isClosed` (Adjoint.lean:501, no extra hypotheses).
  Pure kernel.

Verdict: refuted = false. The finding reproduces on every point it cites.

## P-E1-R2 — refinement of the SUGGESTED FIX (low): closedness is not a leaf declaration

`grep -n "IsClosed\|isClosed" BorelGradeUnbounded.lean` returns NOTHING. The proposed NEW
text says "Closedness and self-adjointness ... are proved in `BorelGradeUnbounded.lean`
(... self-adjoint implies closed)". Accurate reading: self-adjointness is proved there;
closedness is a one-line corollary through `IsSelfAdjoint.isClosed` in `Adjoint.lean`, not
a named theorem in the leaf. Both hold only under `hreal` (real symbol); for a general
complex symbol neither closedness nor self-adjointness of `pvmUnbOperator` is stated
anywhere. The corrected docstring should say so rather than imply the leaf carries a
closedness theorem. Suggested wording is in the StructuredOutput `corrected_claim`.

Probe: lensPE1_01_selfadjoint_kernel.lean (this directory).
