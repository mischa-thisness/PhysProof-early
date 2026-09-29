# refute-prose-P-E3 — findings

## P-E3 — NOT refuted (confirmed, high, stale-prose)

**Claim under test.** SpectralTheorem.lean:263-268 docstring of `SpectralMeasure.RepresentsBorel`
says a value of type `SpectralMeasure (pvmUnbOperator E idℂ _) hsa` "is not yet available";
s913 lands exactly that value as `SpectralMeasure.ofBorelCalculus`.

**Reproduction.**
- `sed -n 263,268p PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean` at HEAD (45a20ce86,
  which contains 000be0c94) shows the verbatim text quoted by the finding. `git blame` dates the
  six lines to 327651b509 (2026-09-17, s904). `git diff --stat 000be0c94^ 000be0c94 -- SpectralTheorem.lean`
  is empty: the landing commit did not touch the docstring.
- BorelGradeUnbounded.lean:1060-1064 defines `noncomputable def SpectralMeasure.ofBorelCalculus
  (E : ProjectionValuedMeasure H) : SpectralMeasure (E.pvmUnbOperator idℂ idℂ_measurable)
  (pvmUnbOperator_isSelfAdjoint E idℂ idℂ_measurable BorelPVM.idℂ_real)` with body
  `⟨E, (pvmRepresentsC_iff_pvmRepresentsBorel _ E).mpr (pvmRepresentsBorel_self E)⟩`.
  Its own docstring (:1056-1059) even says "SpectralTheorem.lean recorded this as unavailable".
- BorelGradeUnbounded.lean imports SpectralTheorem.lean (:124), so the stale docstring is
  upstream of the value that falsifies it.

**Kernel check** — probe `lensE3_01_model_exists.lean`, output `lensE3_01.out`, rc=0, no error,
no "declaration uses 'sorry'":
- `noncomputable example (E) : SpectralMeasure (E.pvmUnbOperator idℂ idℂ_measurable) (…) :=
  SpectralMeasure.ofBorelCalculus E` elaborates — the type is exactly the one the docstring
  calls unavailable.
- `e3_model_representsBorel : (ofBorelCalculus E).RepresentsBorel _ _` via
  `representsBorel_of_structure`, and `e3_model_representsBorel_direct` via
  `representsBorel_iff` + `pvmRepresentsBorel_self`, both close.
- `#print axioms` for `SpectralMeasure.ofBorelCalculus`, `SpectralMeasure.representsBorel_of_structure`,
  `ProjectionValuedMeasure.pvmUnbOperator_isSelfAdjoint`, `pvmRepresentsC_iff_pvmRepresentsBorel`,
  and both probe theorems: `[propext, Classical.choice, Quot.sound]` only.

**Both named prerequisites are closed** as the finding says: self-adjointness of `pvmUnbOperator`
(s902 item (a), JOURNAL/session-904.md:407) is `pvmUnbOperator_isSelfAdjoint` (:832, by transfer
through `pvmUnbOperator_eq_unbOperatorB`); the `PVMRepresentsC` tie for `pvmUnbOperator idℂ` is
`(pvmRepresentsC_iff_pvmRepresentsBorel _ E).mpr (pvmRepresentsBorel_self E)`.

**Assessment of the suggested fix.** Accurate. Two small notes for whoever applies it:
(i) the NEW text makes SpectralTheorem.lean name a declaration in a downstream module
(BorelGradeUnbounded.lean imports SpectralTheorem.lean, not the reverse) — fine for prose, but it is
a forward reference no build checks, so keep the "(`BorelGradeUnbounded.lean`, s913)" location tag;
(ii) the tie named for `pvmUnbOperator idℂ` is more precisely `pvmRepresentsBorel_self` transported
by `pvmRepresentsC_iff_pvmRepresentsBorel`, which the fix already implies. Severity high is per the
rubric ("a docstring claim is false"); no landed statement is affected.

**Verdict.** refuted = false. Kernel-checked.
