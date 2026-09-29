# P-E2 refutation attempt — result: NOT refuted (finding stands, slightly incomplete in location)

## PE2-1 Reproduced: the caveat text is verbatim and untouched by s913
- `SpectralMeasure.lean:4076-4079` reads exactly as the finding quotes (re-read at HEAD 45a20ce86;
  `git show --stat 000be0c94 -- SpectralMeasure.lean` is empty, so s913 did not edit this file).
- The caveat is literally true of the file: nothing in `SpectralMeasure.lean` proves the adjoint-domain inclusion.

## PE2-2 Kernel-checked: the "genuine further theorem" is proved in the leaf and transferred
Probe: `lensPE2_01_adjoint_domain.lean` — rc=0, no sorry warnings, all `#print axioms`
= [propext, Classical.choice, Quot.sound].
- `BorelPVM.mem_unbDomainB_of_adjoint` (leaf :635) is exactly the adjoint-domain inclusion:
  `(∀ x ∈ unbDomainB E f, ⟪y, T x⟫ = ⟪z, x⟫) → y ∈ unbDomainB E f` (re-derived in probe as
  `PE2.adjoint_domain_le_domain_B`).
- `BorelPVM.unbOperatorB_isSelfAdjoint` (leaf :688) is `UnboundedOperator.IsSelfAdjoint`
  (Adjoint.lean:330 — domain EQUALITY with `adjointDomain` + value agreement), not `IsSymmetric`.
- `ProjectionValuedMeasure.pvmUnbOperator_isSelfAdjoint` (leaf :832) transfers it to the operator with
  `domain := pvmUnbDomain E f`, `toFun := pvmUnbOp E f hf` (SpectralMeasure.lean:4220) — the very
  objects `pvmUnbOp_symmetric` is stated on. Probe theorem `PE2.adjoint_domain_le_domain` states the
  caveat's missing half directly on those all-sets objects and closes it from `pvmUnbOperator_isSelfAdjoint.1`.
So "reads as an open problem" is a fair description: the sentence names a theorem as unproved that is
kernel-checked one import away.

## PE2-3 Mis-location (minor): the same stale caveat occurs twice, the finding cites one
- `SpectralMeasure.lean:4093-4095`, the docstring of `pvmUnbOp_symmetric` itself, repeats it:
  "*self-adjointness* in the unbounded sense additionally requires the adjoint's domain to be no larger,
  which is not proved here." The suggested fix should touch both places (or the section header only,
  with the theorem docstring pointing at it). Severity of the finding unchanged (medium, stale-prose).

## Verdict
refuted = false. Claim correct; corrected_claim adds the second occurrence at :4093-4095.
