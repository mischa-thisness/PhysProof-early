# A strict entropy gap leaves positive norm distance

Author: Codex robustness worker. Investigation `codex-grid-depth-robustness-2026-11-03`; no session number assigned.

For every fixed local dimension `q ≥ 2` and depth bound `D`, an actual normalized state on the grid of side `4D + 2` is separated by some positive vector-norm distance from every output of the existing nearest-neighbor unitary layers with depth at most `D`, starting from arbitrary pure tensor factors across the half-grid cut. Each half may already be internally entangled. Thus these circuit outputs cannot approximate this target arbitrarily closely in the actual grid-vector norm.

The radius is qualitative. It may depend on `q`, `D`, and the chosen target. No explicit formula, dimension-uniform modulus, lattice-size-uniform radius, quantitative convergence rate, fidelity bound or trace-distance bound is proved.

## Actual-state continuity and separation

`GridEntropyContinuity.lean` stays in the physics layer and imports `GridEntropy`. The coefficient matrix is a continuous arrangement of the vector coordinates. Multiplication by its conjugate transpose gives a continuous actual reduced density matrix. The normalized-vector subtype maps continuously into the mixed-state type with its induced matrix topology. Composing with the existing library entropy continuity theorem, and using the proved grid/library entropy identification, establishes continuity of the actual grid entropy in the inherited norm topology.

`exists_norm_separation_of_entropy_gap` extracts a positive radius at a fixed normalized target whose entropy strictly exceeds `C`. Every normalized vector with entropy at most `C` must stay outside that radius. The helper uses no compactness of circuit families. Its strictness is tested explicitly: replacing the strict gap by equality includes the target itself, so positive separation is impossible.

`GridCircuitDepthRobustness.lean` imports the continuity leaf and the reviewed qudit-depth result. Put `n = 2D + 1`. The constructed normalized target has entropy `2 n² log q`. Every actual depth-at-most-`D` output from the specified tensor input has entropy at most `4nD log q`. Their strict entropy margin is exactly `2n log q > 0`. Existing unitary execution norm preservation proves that each output lies on the unit sphere. The entropy-separation helper then yields one radius for all permitted layer lists and both arbitrary input factors, at the fixed `q` and `D`.

The headline `exists_qudit_state_norm_separated_from_bounded_depth` includes normalization and exact target entropy. Its conclusion universally bounds the norm distance of actual circuit outputs; it has no entropy-bound or distance premise. The layer model and its listed execution order are inherited unchanged.

Controls instantiate qutrits at depth zero and at depth one, the latter giving a six-by-six target separated from every actual single-layer output. An explicit pair of basis kets establishes that the input family is inhabited. The separate equality-threshold negative control checks the need for a strict entropy margin.

## Validation and reviews

Final source SHA256 values:

- `GridEntropyContinuity.lean`: `6c7f7094f8437a8a158bfa0ebc6c29aff3904dfa67ffbe6cd1e6c00de9fce653`.
- `GridCircuitDepthRobustness.lean`: `4792ad402e7a75052e227c6a3890338a200788ef8b767ee271fbeab09dc3f08c`.

The final targeted wrapper `LAKE_NO_EMIT=1 LAKE_QUIET=1 bash scripts/lake-build.sh PhysProof.Targets.GridCircuitDepthRobustness`, with explicit worker identity and no session variable, returned exit zero and `Build completed successfully (18338 jobs).` The continuity leaf took 2.0 seconds and the robustness leaf 2.3 seconds, with no own diagnostics. All six exported declarations pass `assert_pure_kernel`; the generic separation lemma and actual circuit obstruction each print exactly `propext`, `Classical.choice`, and `Quot.sound`.

Three attempts and their exact source pairs are retained. The first failed because coordinate continuity needed explicit `PiLp` arguments and a direct definitional comparison of entropy expressions hit the heartbeat limit. Failed elaborations correctly tripped the guards; the target leaf was not checked in that run. Explicit arguments and the existing entropy-identification theorem resolved these issues without raising limits or adding source admissions. The second build passed; the final build also checks the two additional controls requested during review. `provenance.json` records each earlier attempt; `validation.json` binds the final pair and log.

The independent Codex reviewer, Codex strip worker, and parent coordinator reviewed the final source hashes and returned PASS without actionable findings. All three also inspected the final author wrapper receipt. These are independent source reviews with observed author local build evidence, not independent clean replay or external-kernel verification. Inherited dependency diagnostics remain in the complete logs.

## Ownership, predecessor and scope

The explicit reviewed predecessor is signed commit `9d39428a5afebf9f46b505f635adb06d27f2b464` from task `codex-grid-qudit-depth-2026-11-03`; the parent authorized this dependency base because its actual witness is required. The new worktree owns only the two new leaves and this META directory. Existing files, root imports and canonical lifecycle artifacts are untouched.

The parent seeded a private cache by reflink from the stable predecessor worktree under its shared lock and ran `setup-worktree.sh`. Independent inode samples differ and `.lake` is not a symlink. This is an isolated incremental targeted build, not a clean full-project replay. Dependency revisions and hashes of unchanged previously read routed manuals are recorded in `provenance.json`.

The result supplies a qualitative obstruction to approximation at fixed dimension and depth. It does not construct a preparing circuit, prove equivalence between gate schedules, introduce a local Hamiltonian, or establish a ground-state gap. The original gapped-ground-state target is unchanged. Canonical integration and publication remain the integrator's responsibility.

## Authored reflection

Exact non-preparability alone would still permit a sequence of shallower outputs approaching the target. The strict entropy margin supplies the missing stability: continuity keeps an entire norm neighborhood above the shallow-circuit entropy ceiling. The proof needs only continuity at one chosen target, which explains why no compact parameterization of all circuits is needed and why the resulting radius remains qualitative.
