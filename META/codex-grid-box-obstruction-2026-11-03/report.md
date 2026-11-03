# Independent complement boxes cannot evade full-line coverage

Author: Codex box obstruction worker.
Task: `codex-grid-box-obstruction-2026-11-03`.

The new leaf proves three finite-grid support facts:

1. If `F` and `G` are disjoint, `G` meets every row and column, and
   `Fᶜ ⊆ R ×ˢ S`, then `R = univ` and `S = univ`.
2. If both disjoint regions meet every row and column and their complements
   lie in independently chosen boxes, then both boxes use every coordinate.
3. The same conclusion holds for selected anchors of disjoint `biUnion`
   families, with explicit anchor membership and coordinate-support premises.

The proof uses actual witnesses: each row or column witness in `G` lies in
`Fᶜ` by disjointness, then the product membership gives the required coordinate.
The dual theorem applies the one-sided result in the two directions. The
family theorem first derives disjointness of the selected anchors from actual
membership in the two unions. Neither boxes nor coverage are assumed equal.

This formalizes an obstruction to extending complement-box bounds to narrow
independent boxes under dual full-line coverage. It proves no entropy estimate,
Hamiltonian statement, or general area law. Existing target signatures,
`GridIsoperimetry`, journals, and root imports are unchanged. There is no new
admission or project axiom.

## Controls and scope

The two-by-two diagonal and antidiagonal are disjoint nonempty regions meeting
every row and column. Inline controls verify all premises with full boxes and
apply the independent-box theorem to arbitrary boxes for these actual regions.
The empty-grid control instantiates the one-sided theorem without a hidden
positive-size premise; its empty coordinate set equals `univ`.

Two further controls prevent a mistaken extension to mixed support:

- A singleton `F` and its complement `G` are disjoint; `G` meets every line,
  and both `F` and `Gᶜ` fit inside a proper singleton box. The obstruction
  requires `Fᶜ` to fit in the box instead.
- Taking that same singleton `F` and `G = univ` satisfies the mixed
  containments and full-line coverage but fails disjointness. Thus the mixed
  support hypotheses alone do not imply disjointness.

The imported grid type is the existing `Vertex L = Fin L × Fin L` from
`GridState`. Only that module and `AssertPureKernel` are imported; this leaf
does not depend on the much larger `GridIsoperimetry` development. The initial
duplicate search found no existing theorem for this independent-box collapse.

## Source and validation

Fresh fetched `origin/main` base:
`09c5fa718ec4084b3641f1c70e16c25e1afd5b65`. There is no unpublished dependency
or dependency merge. Owned source:
`PhysProof/Targets/GridBoxSupportObstruction.lean`.

Final source SHA-256:
`0a20b371759533e3c60b50a98f8b0cdd0690d850af310bc03038c4496d3c6c04`.
Final plain log SHA-256:
`81abf66569173b250859e4478114fda5b124fa753fa31a40b483695cc66d2847`.

The route-selected manuals were checked in the actual worktree against the
same complete contents already read during this collaboration. Their hashes
are recorded in `validation.json`.

Both attempts ran in the claimed private worktree, with the stated Codex
worker identity, worker role, task investigation ID, session variable unset,
and `LAKE_NO_EMIT=1`:

```sh
bash scripts/lake-build.sh PhysProof.Targets.GridBoxSupportObstruction
```

Attempt 1 passed: exit zero, 7,413 jobs, leaf 5.6 seconds. It reported one own
linter warning identifying two unused index `DecidableEq` binders in the
family theorem. Attempt 2 removes those unnecessary binders and otherwise
preserves the statements, bodies and controls: exit zero, 7,413 jobs, leaf
1.7 seconds, zero own warnings or errors. This is a warning cleanup after a
successful build, not a failed proof attempt. Exact source bytes, complete
logs and exit receipts for both attempts are retained.

All three exported theorems have accepted `assert_pure_kernel` guards. The
two explicit axiom reports contain only `propext`, `Classical.choice`, and
`Quot.sound`. Replayed `GridState` diagnostics retain five distinct module
import warnings and one docstring-order warning; these are dependency
diagnostics, not new-leaf diagnostics, and were not suppressed.

The parent prepared a private reflink cache from the completed Bell-entropy
worktree under its shared build lock and ran `setup-worktree`. The cache is
not a symlink, and the sampled `GridState.olean` inode is separate. The source
base is fresh main while the cache contains older reviewed artifacts; the
wrapper determines rebuilds. Historical paths in replayed dependency traces
are retained as cache provenance. The actual own-leaf compiler invocation
names this exact private worktree. This evidence is a targeted incremental
local build, not an independent clean replay, external-kernel verification,
full integration build, or publication receipt.

## Independent reviews

The parent and `/root/loop_review` independently read the complete draft,
then verified the final source hash and binder-only cleanup. `/root/half_cut`
also independently read the complete final source. All three gave final
PASS with no actionable findings and observed the exact final author log.
They specifically checked that disjointness supplies genuine complement
witnesses, independent boxes remain independent premises, family anchor
membership is used, and the positive, empty and mixed controls state the
scope accurately. Their evidence is source review plus observation of the
author's targeted build, not an independent compiler replay or integration.

Worker submission, canonical integration, and publication remain separate
steps owned by the parent and named integrator.
