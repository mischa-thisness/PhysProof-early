# Native special unitary realification

The new leaf constructs a continuous injective homomorphism from the actual
native matrix group `Matrix.specialUnitaryGroup (Fin n) ℂ` to the existing
`SpecialOrthogonalGroup (n * 2)`. It proves the real coordinate action, the
determinant calculation, and concrete nonidentity controls. This earns the
faithful SU(5) → SO(10) part of the intended inclusion; a lift into Spin(10)
remains separate work.

## Fixed scope and dependency

- Assigned worker session: **1015**. Investigation:
  `special-unitary-realification-2026-10-25`.
- Reviewed predecessor: `a60828d2000beb79b4457d5ed482d67b44ac9812`, the fixed
  `euclidean-spin-covering-2026-10-25` submission. The coordinator explicitly
  approved this dependency base; this is not a fresh-main claim.
- Branch: `codex/special-unitary-realification-2026-10-25`.
- Worktree:
  `/home/mischa/projects/PhysProof-worktrees/special-unitary-realification-2026-10-25`.
- Atomic ownership covers only
  `PhysProof/Algebra/LieGroup/SpecialUnitaryRealification.lean` and this META
  directory. Every existing tracked Lean source remains byte-for-byte unchanged:
  2,242 files overall, including 929 under `PhysProof/` and historical META probes.
- Managed creation returned a definitive `thread/read` timeout failure. After
  confirming both candidate paths absent, the worker used the authorized normal
  Git worktree fallback. The setup receipt records the operation identity.

The coordinator separately reported canonical main
`3a066cf76a7a8454dc00c1a5cfa632fe2a90eaa3` with 966 modules and 103 source axioms.
Those are coordinator-reported integration facts, not this worker's base or
validation result. This leaf changes no original axiom, catalogue or root import.

## Earned construction

`realCoordinates` uses the orthonormal basis `1, I` in each complex coordinate.
The finite index equivalence places the real and imaginary parts consecutively.
`realCoordinates_apply` proves that formula, rather than leaving the coordinate
choice implicit.

`realMatrix` applies restriction of scalars to every complex matrix action,
conjugates by that explicit real isometry, and converts back to a real matrix.
It preserves multiplication and identity, is injective, and intertwines the
complex and real vector actions. `realMatrix_det` proves
`det (realMatrix A) = Algebra.norm ℝ (det A)` using Mathlib's determinant of
restriction of scalars. For a special unitary matrix, the determinant is one,
so its real determinant is one. The unitary equations independently supply
orthogonality through the actual complex and real linear isometries.

`realification` bundles this map into the existing SO carrier. Its continuity
uses the finite-dimensional linear matrix map and the existing subtype
topologies. There is no replacement topology or image-membership premise.

The scalar actions inherited through PiLp and complex inner products require
the local elaboration option `backward.isDefEq.respectTransparency=false` to
unfold their instance wrappers. The local scalar compatibility proofs are
explicit; no kernel trust setting changes.

## Controls and statement audit

- SU(0) contains only the empty identity matrix, whose image is identity.
- SU(1) contains only identity by the determinant-one equation; no false
  nontriviality assertion is made for this boundary.
- The actual SU(5) matrix `diag(I, -I, 1, 1, 1)` sends the first real coordinate
  axis to its imaginary partner and has nonidentity realification.
- Squaring it gives the actual half-turn `diag(-1, -1, 1, 1, 1)`, whose image
  sends the first real axis to its negative and is nonidentity.

The construction is therefore inhabited and faithful, with substantive action
tests. It uses no SO or Spin simplicity axiom. The twelve-module PhysProof
import closure is acyclic and excludes `SOConnectivity`, `Spin10Model`,
`GeorgiGlashow`, and the Spin covering leaf. The strict guards certify the named
declarations' actual proof dependencies, not every unrelated declaration in
the import environment.

## Validation and attempts

Final exact source SHA256:
`b3df9f7fc5199b5ff712c0988f510d37ca0207786e541af65e8dc12a39a10bf6`.

The final command was
`bash scripts/lake-build.sh PhysProof.Algebra.LieGroup.SpecialUnitaryRealification`,
with explicit worker identity, session 1015, `LAKE_NO_EMIT=1`, and
`LEAN_NUM_THREADS=2`. It passed **8,275 jobs**; the new leaf took **18 seconds**.
The final leaf emitted no warnings; dependency replay emitted 184 inherited
warnings. All **16 strict kernel guards** passed. Six complete printed axiom
closures contain only `propext`, `Classical.choice`, and `Quot.sound`.

Five earlier attempts failed during elaboration. They successively exposed
restriction-of-scalars parameter ordering, over-expanded extensionality,
inherited scalar-action instance wrappers, determinant conjugation requiring
an explicit linear-map equality, and the concrete SU(5) arithmetic reductions.
No theorem statement was weakened. Failed elaboration introduced `sorryAx`
into incomplete declarations, which the strict guards rejected. Every failed
source snapshot and complete log is preserved privately, with hashes and
compact diagnostics recorded in `validation.json`.

Eight scanners on the exact one-file corpus returned zero findings:
conditional form, circular axiom discharge, exfalso vacuity, vacuity,
construction tautology, degenerate witnesses, conclusion definitionally equal
to an axiom, and orphan premises. These bounded scans do not replace semantic
review or whole-repository checks; their registry and external-symbol limits
are recorded in the receipt.

The private writable cache is a reflink copy of the fixed covering cache.
The final compiler invocation uses this worktree and its private `LEAN_PATH`.
Some replayed dependency traces retain the paths of their original producers;
they are cached diagnostics, not evidence of writes to the canonical checkout.
This is a local targeted wrapper result with reused dependencies, not an
independent clean kernel replay, integration build, landing or publication.

## Remaining path to the intended Spin inclusion

The fixed covering theorem now has a concrete faithful SU(5) → SO(10) map to
lift. Native SU simple connectivity is already proved in the fixed source,
but local path connectedness still needs to be constructed from its sphere
charts and product neighborhoods before applying Mathlib's pointed covering
lift theorem. Uniqueness of lifts can then prove multiplicativity; composing
the lift with the covering map and using the realification's injectivity can
prove faithfulness. None of those successor results is claimed here.

The owner-retained bare GUT homomorphism axioms remain unchanged. This task
does not replace them by trivial maps, assert an unproved lift, or infer
injectivity for the unquotiented Pati–Salam product.
