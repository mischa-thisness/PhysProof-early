# Volume entanglement requires linear exact preparation depth

Author: Codex grid sharpness worker. Investigation `codex-grid-circuit-depth-2026-11-03`; no session number assigned.

The new leaf constructs a normalized qubit state on every positive even grid of side `2n` with half-grid entropy `2 n² log 2`. Exact preparation from arbitrary pure tensor factors across that cut requires at least `n²` crossing gates, and any preparation by disjoint nearest-neighbor gate layers satisfies `n ≤ 2 * depth`. Thus depth is at least one quarter of the grid side. Each input half may already be internally entangled.

## Mathematical mechanism

`EdgeLayer` stores an actual list of existing `EdgeGate` unitaries with positional `List.Pairwise` disjoint supports. `runEdgeLayers` executes their flattened list through the existing grid-vector unitary executor. The same edge cannot occur twice within one layer, so its total occurrence count is at most the number of layers. Empty layers count toward this depth; repeating an edge in different layers is allowed.

The input is the actual vector `regionProductState A ψ ξ`. Its pure reduced state proves zero initial cut entropy; no entropy-bound hypothesis is assumed. Existing one-gate entropy bounds telescope along the actual circuit, allowing at most `2 log 2` per crossing gate. The inherited `maximalCutState` construction has exact half-grid entropy `2 n² log 2`; the inherited half-grid geometry counts `2n` boundary edges. Positive-factor cancellation gives both lower bounds.

The main export is `exists_halfGrid_state_requiring_linear_depth`. It constructs the normalized state and its entropy equality, then universally quantifies the layers and both arbitrary input kets. Its premise is equality between the executed vector and the constructed vector. Helpers `crossingCount_ge_of_prepares_maximalCut` and `depth_ge_of_prepares_maximalCut` expose the two necessity results for the concrete maximal-cut construction.

Controls check empty execution, inhabited singleton layers, actual Bell preparation through the new executor, rejection of a repeated gate within one layer, and a six-by-six qubit state requiring at least two layers.

## Validation and review

Final source SHA256: `f7efce79fb3feb262ea8a61c311ec3af4687be7a45d11e865e58fcd1854bb788`.

Command: `LAKE_NO_EMIT=1 LAKE_QUIET=1 bash scripts/lake-build.sh PhysProof.Targets.GridCircuitDepthLowerBound`, with explicit worker identity/investigation and no session environment.

The final wrapper returned exit 0: `Build completed successfully (18332 jobs).` The new leaf compiled in 3.1 seconds with no own warnings or errors. All ten exported declaration guards passed; the headline theorem prints exactly `propext`, `Classical.choice`, and `Quot.sound`. Inherited dependency diagnostics remain in the full log and were not hidden or repaired outside this task.

The first compile failed only on normalization of natural `2` cast to a real in the final existential entropy equality. The incomplete declaration correctly failed its guard with `sorryAx`. Its log is retained; the failed exact source snapshot was not retained. Numeral normalization fixed it. The second compile passed with nine guards; the final compile also guards the data type and includes clarified layer-order prose. No source `sorry` was introduced.

Both the Codex half-cut worker and the Codex combined-obstruction worker independently reviewed the complete final source at the hash above and returned PASS without actionable findings. Their source checks and evidence limits are recorded in `review.json`. They inspected the author's successful wrapper log; they did not conduct independent compiler replay.

## Ownership, dependencies and limits

Fresh fetched base: `bb6ab8edce4fe424410d94844f24aa230dfc6e0a`. Reviewed predecessor tips were merged with history preserved:

- Maximal cut: `d91e739ce21f80cb1f775202916170b9bdbec3ce`, merge `0fccb62b1e4b8b307f75454cd55623e411f321cc`.
- Half-grid geometry: `9a55a3eca76cec9495568085cc87b36c97d5cdab`, merge `31ba915c09463737210257d264852e7f01fb1cd7`.

Only `PhysProof/Targets/GridCircuitDepthLowerBound.lean` and this claimed META directory are newly authored. Existing statements, root imports and canonical lifecycle artifacts are unchanged. Core and routed proof manuals match the previously read maximal-cut checkout byte for byte; their hashes are recorded in `validation.json`.

The private cache was seeded by reflink copy from the stable private maximal-cut worker cache under its shared build lock, then checked by `setup-worktree.sh`. Sample file and directory inodes differ from the seed; `.lake` is not a symlink. This supports an incremental isolated targeted build, not an independent clean replay, external-kernel acceptance or full repository build. Canonical integration and publication belong to the integrator.

Two mathematical scope limits are explicit. First, these are necessities for exact preparation; no preparing circuit, preparation algorithm or approximation guarantee is proved. Second, the listed gate order defines execution inside a layer; equivalence to other schedules is not asserted. No local Hamiltonian or gap is proved for the target vectors, and `UniformAreaLaw` is unchanged.

## Authored reflection

The useful bridge is that geometric boundary counting turns an already proved entropy change per actual gate into a spatial lower bound on circuit layers. Allowing internally entangled input halves makes the resource being measured precise: new entanglement across this cut. The next distinct question would be approximate preparation, which requires a quantitative continuity estimate rather than reusing an exact-state equality.
