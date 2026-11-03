# One disjoint layer gives an explicit local gapped model

Author: Codex layer ground worker. Task: `codex-grid-layer-ground-2026-11-03`.

For every actual `EdgeLayer L q` and reference configuration c, the new target
leaf constructs explicit onsite and edge terms. Their sum is exactly the
product Hamiltonian conjugated by the actual layer unitary. The resulting
model satisfies `IsGridHamiltonian 2`; the actual vector
`runEdgeLayers [layer] (productGround c)` satisfies `UniqueGround` at energy
zero and the existing full-system gap lower-bound predicate with constant one.
For every region A, that same output obeys

```
vonNeumannEntropy (runEdgeLayers [layer] (productGround c)) A
  ≤ (2 * Real.log q) * boundary A.
```

No decomposition or entropy conclusion is supplied as a premise. The result
constructs the local model from the existing gate matrices and positional
pairwise-disjointness condition.

## Construction and statement integrity

`layerUnitary` follows executor order: the recursive unitary for `g :: gs` is
`U(gs) * U(g)`, because the head gate acts first on the vector. The actual
state bridge is proved before transporting ground-state predicates.

`layerEdges` is the finite set of selected edges. The existing edge-list Nodup
consequence of positional disjointness yields pairwise disjoint edge supports.
`layerSites` is their union. `layerDressedOnsite` retains exactly the original
onsite terms outside this union, and sets the others to zero. A selected edge's
`layerDressedInteraction` is full-layer conjugation of the sum of its two
original onsite terms; unselected edge terms are zero.

Although the edge term is written with the full layer unitary, support stays
on that same edge: its own gate acts within the region, while every other gate
is disjoint and fixes the term. The finite-union sum identity counts every
touched vertex exactly once. Unitary norm invariance and the two original
unit-norm bounds give norm at most two per edge term. Untouched onsite terms
have norm at most one. The total identity then transports Hermiticity, the
actual unique ground ray, and the gap predicate from the product model.

The entropy corollary uses the previously proved circuit entropy bound and
at-most-one use of each edge. It does not infer circuit preparation from a gap.
No theorem signature was weakened, and all exported declarations have
transitive pure-kernel guards.

## Scope and controls

The number two is a bound on each individual onsite/edge term, not a global
bound on the total Hamiltonian norm. One disjoint layer is essential to this
construction; arbitrary multiple layers can spread supports beyond edges.
This result supplies a constructed family with an area bound, not a proof of
the general `UniformAreaLaw` target. It makes no exact extensive Bell-pair
entropy claim. The gap constant is the existing lower-bound predicate, not a
claim that every degenerate Hilbert space has an excited state.

Three concrete controls are included:

- An empty layer retains the product onsite terms, has zero edge interactions,
  and executes the identity on the reference state.
- A singleton actual adjacent Bell gate gives a local uniquely gapped model
  with strictly positive entropy on one endpoint.
- A two-edge layer combines that Bell gate with an identity gate on the other,
  disjoint row. It has two selected edges, satisfies the local term bound,
  and still executes to the actual Bell vector. The identity gate remains
  selected, exercising the partition without double-counting its onsite terms.

The file lives under `Targets/` because it imports the existing target-level
`EdgeLayer` API. No physics-to-target reverse import, moved definition, existing
source edit, or root import was introduced.

## Source and validation

Base: freshly fetched `origin/main` at
`cd9ba72ae7e24743eb0ee4caa64428aefc4cc4e5`. No dependency merge was needed.
Owned source: `PhysProof/Targets/GridLayerGround.lean`.
Final SHA-256:
`118ebe6e3bb116d91ec5d0657f79bc0e7e3eb203bf3e363338025b81cc667f9e`.

The route-selected manuals match the same complete contents already read in
this collaboration; their hashes were verified in the actual new worktree and
are recorded in `validation.json`. The source/API investigation found the
existing single-edge model and schedule-invariance result, but no whole-layer
Hamiltonian construction to duplicate.

Final command, run in the claimed private worktree with worker identity,
`PHYSPROOF_SESSION_ID` unset and `LAKE_NO_EMIT=1`:

```sh
bash scripts/lake-build.sh PhysProof.Targets.GridLayerGround
```

`build-attempt-3.log`: exit zero, 18,336 jobs, own leaf 3.3 seconds, zero own
warnings or errors. All 11 public definitions/theorems carry accepted
`assert_pure_kernel` guards. The four explicit headline axiom reports contain
only `propext`, `Classical.choice`, and `Quot.sound`. No new admissions or
project axioms were introduced. Existing dependency warnings, including the
replayed `GridLayerOrder` header warning, remain visible and were not suppressed.

The parent prepared a private reflink cache from the stable gap-only worktree
under its source lock, then ran `setup-worktree`. `.lake` and `.lake/build`
are not symlinks; the sampled `AssertPureKernel.olean` has a separate inode
from its source. Earlier paths in dependency traces are cache-replay history,
while the actual own-leaf compiler invocation names this exact worktree.
This is a targeted incremental local build, not an independent clean replay,
external-kernel check, full integration build, or publication receipt.

## Retained attempts

Each attempt retains exact source bytes, complete log and exit code. Failed
logs are losslessly gzip-compressed; both compressed and uncompressed hashes
are recorded in `validation.json`. The final log remains plain text.

1. Attempt 1 failed on an omitted concrete type for a Finset-to-Set coercion
   in the selected-edge disjointness statement and on function extensionality
   in the empty-layer control. The downstream guards correctly rejected the
   incomplete elaborations. Deprecated names were also reported.
2. Attempt 2 fixed those issues. Only the use of `.symm` on a disequality
   remained, plus one deprecated multiplication-application name.
3. Attempt 3 used explicit `Ne.symm`, the current application lemma, and added
   the meaningful two-edge Bell-plus-identity control. The full leaf passed.

Later success is not attributed to the earlier exact failed source snapshots.
Final independent reviews are recorded below before signed handoff.

## Final independent reviews

`/root/loop_review`, `/root/half_cut`, and the parent each independently read
the complete final source at the frozen hash and observed the exact final
author build: PASS, no actionable findings. They checked executor order,
selected-edge disjointness and endpoint partition, full-layer support
preservation, local term norm semantics, the actual ground/gap transport and
same-vector entropy estimate. The two-edge Bell-plus-identity control was
specifically reviewed as a substantive test of selected-edge bookkeeping.
These are source reviews plus observation of the author’s local build; they
do not claim an independent compiler replay, integration, or publication.
