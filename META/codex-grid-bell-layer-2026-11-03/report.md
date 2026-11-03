# Disjoint local gates prepare an exact Bell pair on every selected edge

Author: Codex Bell layer worker. Investigation: `codex-grid-bell-layer-2026-11-03`.

Two new leaves construct a Bell pair on any actual edge of a qubit grid and
execute these gates on any list of pairwise-disjoint edges. The actual final
density matrix on each entire selected edge is the pure canonical Bell state.
Both endpoint entropies equal `log 2`. The same output is the unique ground
state at energy zero of the explicit nearest-neighbor model from
`GridLayerGround`, with each onsite/edge term bounded by two and full-system
gap lower bound one.

The construction depends only on the selected geometric edges and their
pairwise disjointness. It does not take a desired marginal, entropy formula,
local Hamiltonian decomposition, ground predicate, or gap predicate as a
premise. Existing statements and files are unchanged.

## Construction and mathematical boundary

`GridEdgeBell.lean` proves that the endpoints of an actual forward edge are
distinct. Their ordered values give an equivalence from local configurations
to two qubit labels. Reindexing the existing Hadamard/CNOT unitary along this
equivalence gives `edgeBellGate`. Its zero-input column is exactly the MES ket,
so `liftLocal_productGround_of_column` identifies the actual prepared vector
with `edgeBellState`, a normalized region product with zero exterior.

The whole-edge reduction is the pure local ket. For each endpoint, the proof
splits the edge by the other singleton, identifies the local ket in those
coordinates, and uses the existing nested partial-trace theorem. The reversed
split uses symmetry of the MES coefficient. The actual endpoint entropy is
computed from the uniform qubit marginal; it is not inferred from an assumed
Bell label.

`GridBellLayer.lean` builds the canonical `EdgeLayer` from the disjoint edge
list and executes it on the zero product vector. To compute a selected pair's
reduction, the proof permutes its gate to the front using the existing actual
execution invariance. After this gate prepares its Bell vector, every later
gate is disjoint from the selected edge. Induction using
`reducedDensity_liftLocal_disjoint` preserves the actual reduction, including
on either endpoint. Thus the final full pair is pure Bell, a stronger claim
than merely two individually mixed sites.

The target leaf composes that exact same executor with the explicit dressed
onsite and edge terms of the reviewed predecessor `GridLayerGround`. The
number two bounds each term, not the total Hamiltonian norm. The gap is the
existing lower-bound predicate, not a claim of an excitation in a trivial
Hilbert space. The physics leaf imports only physics/library sources; only
the target leaf imports the target-level `EdgeLayer`/local-model API.

No additive `m * log 2` entropy formula for a cut meeting multiple pairs is
proved here. No general gapped-ground-state area law, optimal gap, approximate
preparation statement, or asymptotic continuum claim is made.

## Concrete controls

- A vertical edge at `(1,2)` to `(2,2)` on a 3×3 grid has an actual normalized
  prepared vector and both positive endpoint entropies, testing orientation
  and location beyond the original 2×2 example.
- Two nontrivial canonical Bell gates on the two rows of a 2×2 grid give two
  whole-edge pure Bell marginals and both endpoint entropies for every
  selected edge.
- The empty list executes to the actual zero product vector.
- A repeated edge fails the disjointness condition because its support
  contains its first endpoint.

## Source and validation

The exact signed predecessor is
`611a60a7f06b5228ceff9bb007850dc8ca721d4e`, explicitly assigned by the parent
because the second leaf composes its one-layer local-ground construction.
No dependency merge or canonical lifecycle action was performed by this worker.

Owned source files:

- `PhysProof/Physics/Quantum/GridEdgeBell.lean`, SHA-256
  `0c27e70b44d23d8b05ff67ba1c608d526d6f39fc4db2ef457da803ed7e542a98`.
- `PhysProof/Targets/GridBellLayer.lean`, SHA-256
  `cd2f3bdae0ad313b8032a5bd0840599bb8630a02d7baf7d44f8ded1c4244c521`.

The final command is recorded exactly in `validation.json`: the mandatory
wrapper targets both leaves with the worker's identity, investigation ID,
`LAKE_NO_EMIT=1`, and no assigned session. Attempt 3 exited zero after 18,340
jobs. The target leaf compiled in 3.1 seconds. The unchanged physics leaf
compiled successfully in attempt 2 in 10 seconds and its result was replayed
in the final wrapper invocation. Both final source snapshots match the current
bytes. Six explicit axiom reports contain only `propext`, `Classical.choice`,
and `Quot.sound`; all sixteen named exports have transitive kernel guards.
There are no diagnostics from the two final leaves. Inherited dependency
warnings/admission diagnostics remain in the full logs and are not attributed
to these exports.

Attempt boundaries are preserved:

1. The initial physics-only attempt failed on subtype equality, a finite-set
   singleton difference simplification, and a ket coercion in a rewrite.
   This was not a validated package.
2. After those fixes, the physics leaf and its nine guards passed. The combined
   invocation failed because a target `change` required explicit normalization
   of mapped/flattened lists. The target also had two long-line warnings.
3. Explicit list simplification and line wrapping completed the target proof
   and all controls, without changing theorem statements. The combined wrapper
   passed. All source snapshots, exit sidecars, and lossless logs are retained.

This is a targeted incremental build using the worker's private seeded cache,
plus source-bound independent reviews. It is not an independent clean replay,
external kernel verification, canonical integration, or publication. The parent
owns registry submission and hands fixed signed commits to Gemini for integration.

The signed source commit is `1384e99472db0cd761143656859d854eab0dd8a6` (`G mischa <github+mischa@thisness.us>`). Parent and
Codex maximal_cut final independent reviews passed at both frozen source
hashes; details are retained in `reviews.md`. Normal source commit hooks
passed, with the expected advisory catalogue-drift warning and no mutation
of the canonical catalogue. Registry handoff, integration and publication
remain parent/integrator work.

A third independent final review from Codex half_cut arrived immediately after
the evidence commit and is retained as an additive signed followup. It passed
at the same frozen source hashes and distinguished the earlier physics compile
from the final replay. No source bytes changed.
