# Actual nondisturbing finite quantum readout

Author: Codex finite quantum nondisturbance worker. Assigned session 1015.
Task: `finite-quantum-record-nondisturbance-2026-10-25`.
Exact reviewed dependency: `55290c610bb40beaf7b8827bd1b2c649acd611d1`, task
`finite-quantum-perfect-records-2026-10-25`.

The new leaf constructs actual completely positive readout branches and an
actual trace-preserving quantum channel from the preceding support-projector
POVM. On each selected record, the correct branch returns the original density
matrix, every wrong branch is zero, and the nonselective channel returns the
original density state. It also constructs an actual normalized cq joint state
and proves that acting locally on its quantum record leaves the whole cq state
unchanged, with zero-weight terms handled explicitly.

## Construction and mathematical content

The preceding `selectedPOVM` uses support projections `P_j` for selected labels
and zero for the others. Its default effect receives the complementary operator
`R = 1 - sum_j P_j`. This leaf proves `P_j R = 0`, that the completed effects
`E_j` are actual star projections, and that distinct completed effects have
zero product. Their sum is one by the preceding proved POVM normalization.
The explicit default label may be inactive.

`effectBranch Λ j` is the actual pinned `CPMap` whose matrix action is
`X -> E_j X E_j`. Complete positivity is proved by matrix conjugation. For an
arbitrary effect this is just conjugation by that effect; the name does not
identify it with the square-root instrument of a general nonprojective POVM.
For the earned projective effects it is precisely the projective Luders branch.

`projective_kraus_normalized` proves `sum_j E_j^* E_j = 1` from projectivity and
POVM normalization. `ludersChannel` uses that equality in the existing
`CPTPMap.of_kraus_CPTPMap` constructor, with actual complete positivity and trace
preservation. `ludersChannel_map` proves, for every input matrix, that this
channel is the sum of the displayed CP branches. Thus the finite instrument is
an explicit CP branch family with a CPTP sum, not a new opaque bundle whose
fields assume the desired properties.

For every normalized input state, `effectBranch_trace` identifies the branch's
unnormalized output trace with its actual Born probability; the probability
bounds follow. For every selected record `rho_i`, the complement annihilates
that state and the actual identities are

```
E_j rho_i = if j=i then rho_i else 0
E_j rho_i E_j = if j=i then rho_i else 0
ludersChannel(rho_i) = rho_i
Born(rho_i,j) = if j=i then 1 else 0.
```

The second multiplication is justified by Hermitian conjugation, not by assuming
commutation or copying the left-action conclusion into a new premise. The
channel equality is an equality of actual `MState` values. The branch statement
retains unnormalized zero outputs: no division by a zero-probability outcome or
invented normalized postselected state is used.

## Actual cq extension

`cqState w rho` is an actual `MState (labels x recordDimension)` with matrix

```
sum_i w_i * (|i><i| tensor rho_i).
```

The classical pointer states use the actual point-mass distribution. Positivity
is proved termwise and trace one follows from the normalized prior. `localReadout`
is the actual CPTP tensor product of the identity on the label register and the
constructed record channel. The pinned binary tensor-product channel theorem
passes a strict standard-only guard; the admitted finite `piProd` interface is
not used.

`localReadout_record_product` proves the tensor action on each selected record.
Linearity then gives `cqState_nondisturbance`. Its support condition says only
that every nonzero-weight label is selected. Zero-weight labels contribute zero
and need no orthogonality condition with active records. Uniform three-label cq
data and the inactive-duplicate prior both instantiate this joint-state result.
This is a concrete cq family with one record subsystem. It neither derives
conditional independence of multiple fragments nor infers SBS from readout.

## Controls

- Three distinct mixed records on `Fin 3 x Fin 2` are each uniform on their own
  two-dimensional block. The concrete `mixedReadout` and `mixedChannel` have
  correct Born probability one, retain the correct branch, annihilate wrong
  branches, and preserve every record. The control retains the proof that
  each density matrix is not idempotent. The uniform cq state is preserved too.
- The actual prior `(1/2,1/2,0)` and records
  `(basisZero,basisOne,basisZero)` use inactive label 2 as the explicit default.
  The constructed instrument has weighted success one and preserves both
  active records. The inactive duplicate is also preserved, but is reported
  as active label 0 with probability one and as its own label 2 with probability
  zero. Its product with active record 0 is nonzero. Preservation and successful
  identification are therefore explicitly distinct. The full cq state with
  this prior is also preserved.
- The earlier actual three-label ensemble containing the noncommuting mixed
  pair remains unreadable by any perfect labeled POVM. A concrete basis
  projective channel sends `xState r` to `zState 0`, the maximally mixed qubit.
  At `r=1/2`, a direct off-diagonal entry proves that this particular readout
  changes the state. This does not claim that every channel must disturb an
  overlapping ensemble; the identity channel plainly preserves states without
  reading their labels.

## Pinned API and original-specification boundaries

The construction uses the proved `MatrixMap.conj_isCompletelyPositive`,
`MatrixMap.of_kraus_isCompletelyPositive`, and
`MatrixMap.IsTracePreserving.of_kraus_isTracePreserving`. Their sources derive
positivity under ancillas from matrix congruence and trace preservation from
cyclicity and the earned Kraus sum. The actual bundled constructor and tensor
channel are included in strict transitive guards.

The pinned `POVM.measureForget_eq_kraus` is an admitted `proof_wanted` declaration.
It is deliberately unused: this leaf constructs its own explicit Kraus channel
and proves its matrix action. The other admitted generic `MatrixMap.exists_kraus`
and finite tensor `CPTPMap.piProd` are also unused. No admitted trace-norm,
quantum-entropy, or original QD axiom enters the named closures.

The original `StrongQDImpliesApproxSBS` opaque proposition and
`strong_qd_implies_approx_sbs` axiom remain unchanged. No basis-free
`DensityOperator` representation adapter or specification migration is silently
performed. No quantum discord/Holevo equality theorem, general approximate SBS
reconstruction, multi-fragment independence, or arbitrary-joint-state
nondisturbance is claimed. The actual cq reconstruction proved here is exactly
the displayed finite mixture, not a premise that an arbitrary joint state has
that form. No original axiom is retired or added. Every preceding source and
foreign-owned path, including permanent paper admissions, remains untouched.

## Validation, provenance and ownership

The final `validation.json` binds exact source bytes and Git blob, toolchain and
package pins, private wrapper command, source snapshot, raw log, all attempts,
strict guards and complete printed closures. Compact `validation-output.txt`
contains the actual final leaf output. The scoped honesty scan receipt reports
its actual findings and limitations rather than substituting for kernel checks.

The private cache donor is the exact reviewed 55290 predecessor. `cache.json`
records 2,288 matching source/config files, the full match-manifest hash/path,
and distinct worker/donor inodes. This is incremental private cache reuse, not
an independent clean build, multi-kernel replay, full-project integration or
publication. Imported QuantumInfo output replays five native compiler PANIC
diagnostics under `QuantumInfo.Finite.CPTPMap.CPTP`, alongside admission warnings;
`imported-diagnostics.json` preserves their exact section, lines and raw-log hash.
Those inherited diagnostics are distinguished from this leaf's own compilation
and standard-only theorem closures. Codex reading coverage remains unverified
by the Claude-specific transcript checker.

One managed worktree request completed normally after a pending status call:
`b3fb24be-d6d8-4533-a222-71bf237453e0`. No duplicate or fallback checkout was
created. Seats/claims were inspected before the exact leaf+META claim. The
assigned identity, session 1015, private two-thread builds and `LAKE_NO_EMIT=1`
are explicit. Root owns canonical source, lifecycle, full integration checks,
main and publication. This worker submits only a fixed signed branch.

Final attempt 07 passes 8312 jobs; the new leaf takes 21 seconds and emits no
warnings. All 35 strict guards pass and all 17 complete printed closures contain
only `propext`, `Classical.choice` and `Quot.sound`. All nine scoped heuristic
scans report zero findings. These distinct evidence grades remain separate.
The exact 447-line source SHA256 is
`8333e3517b7467e72382516be9a030f5e939d522e2fc29db9a328be6e0901fe0`.

All seven source snapshots and full raw logs remain available with hashes.
Attempts 01, 02, 03, 05 and 06 failed; attempts 04 and 07 passed. The failures
exposed coercion/normal-form obligations in matrix actions, an `omit`/doc-comment
syntax issue, and real-scalar linearity/coercion in the cq extension. Attempt 04
validated the complete operator instrument and controls. Attempt 07 additionally
validates the actual normalized cq state and its local CPTP preservation. No
failed attempt or imported diagnostic was erased.
