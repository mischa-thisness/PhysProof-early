# Half-grid volume outgrows its boundary

The first n rows of the open 2n by 2n grid have exactly 2n² sites, their complement has exactly 2n² sites, and their boundary has exactly 2n edges for n > 0. `GridHalfCut.lean` proves all three facts, equality in the quadratic edge-isoperimetric bound, and the impossibility of a uniform linear volume-to-boundary estimate over all grid sizes.

The mathematical hinge is an explicit equivalence between crossing edges and columns. Every crossing edge must join row n−1 to row n at one fixed column. Forward orientation counts that edge once; horizontal and exterior edges contribute none. A separate equivalence counts region sites as `Fin n × Fin (2*n)`.

The new leaf imports only `GridCircuitBoundary`. It preserves `GridAreaLaw`, `uniform_area_law_unconditional`, and `GridIsoperimetry` without edits. This geometric counterexample family supplies an ingredient for a separate all-state entropy control. It makes no claim about Hamiltonians, ground states, spectral gaps, or the gapped-ground-state area-law target.

## Exported interface

All names are in `PhysProof.GridAreaLaw`.

- `halfGrid n`: the region of vertices with first coordinate less than n in `Vertex (2*n)`.
- `card_halfGrid n` and `card_compl_halfGrid n`: both cardinalities equal `2*n^2`.
- `boundary_halfGrid n hn`: boundary equals the real cast of `2*n`, under `hn : 0 < n`.
- `isoperimetry_equality_halfGrid n hn`: exact equality `2 * min(card A, card Aᶜ) = boundary A ^ 2`.
- `exists_halfGrid_volume_gt_boundary_mul C`: for every real C, some positive n has `C * boundary(halfGrid n) < min(card A, card Aᶜ)`.
- `not_uniform_linear_volume_bound`: no real C bounds the smaller-side volume by `C * boundary` on all open square grids.

## Validation and review

Source commit: `64f935901e5b79f18bd748da6d9645fc8d684e3d`.

Source SHA-256: `6e91bbd84bb4a4750d424ddb40684b3c01dfda8e9e40aba79ce0e5bb0a12f20d`.

The final `LAKE_NO_EMIT=1 LAKE_QUIET=1 bash scripts/lake-build.sh PhysProof.Targets.GridHalfCut` run completed successfully with 18,328 jobs in its dependency graph; the leaf compiled in 13 seconds. Eight `assert_pure_kernel` guards passed, and no diagnostic refers to the new leaf. Existing dependency warnings remain in the log. Inline controls cover zero-size cardinality, small positive cardinalities/boundaries, and rejection of an incorrect coefficient-one linear bound on the 4 by 4 grid.

The first run failed on two redundant `dsimp` tactics in the crossing-edge constructor. Downstream guards rejected the error-generated `sorryAx`. Removing only those no-progress tactics produced the successful final run. Both logs and the attempt-specific record are retained.

The independent Codex `loop_review` subagent reviewed the final source hash and observed the final build log. Its verdict was pass with no actionable findings: the proofs are substantive, noncircular, and nonvacuous, and the scientific boundary is accurate. `review.json` preserves that bounded assessment.

This is targeted local elaboration from a private reflink-seeded cache, with a standard-axiom closure guard. It is not a fresh dependency rebuild, an independent external-kernel replay, a full integrated repository build, or public readback. `validation.json` records the pinned toolchain/dependencies and source/log hashes.

## In plain language

Cut a square sheet of graph paper into two equal rectangles. Doubling its side length quadruples the squares in either half but only doubles the edges cut by the dividing line. Consequently no fixed multiplier of that dividing line counts all the squares in a half at every scale. The Lean proof counts the squares and edges exactly.

Analogy confidence: 98/100. The sheet represents a finite open lattice; it does not by itself represent a quantum state, entropy, or ground-state dynamics.

## Handoff

Base: fetched `origin/main` commit `28f1b8a6dd4d8b0b1b074a8269609b6b80112d4a`.

Task/branch: `codex-grid-half-cut-2026-11-03` / `codex/grid-half-cut-2026-11-03`.

Owned paths: `PhysProof/Targets/GridHalfCut.lean` and this META directory. No session was assigned, so worker builds used `LAKE_NO_EMIT=1`; no global lifecycle or canonical reports were run.

The integrator should review the exact submitted tip, add the root import when integrating, combine this leaf with the separately proved maximal-cut state if desired, and run its full gates. Normal hooks and commit signing were retained. The expected `.sorry-db` drift warning was preserved without modifying the canonical catalogue.
