# Qudit size does not remove the geometric preparation lower bound

Author: Codex qudit worker. Investigation `codex-grid-qudit-depth-2026-11-03`; no session ID assigned.

For every local dimension `q ≥ 2`, a normalized state on a `2n × 2n` grid attains half-grid entropy `2 n² log q`. Preparing that state exactly from arbitrary pure tensor factors across the cut requires at least `n²` crossing gates and satisfies `n ≤ 2 * depth`. Each input half may already contain internal entanglement. The proved lower bound on depth is independent of the local dimension; no equality of optimal depths is asserted.

The fourth export makes the obstruction explicit for a requested depth bound: for every `D`, a grid of side `4D + 2` has a normalized state that every circuit of depth at most `D` fails to prepare from such inputs. The state has a proved exact entropy, rather than merely an abstract impossibility specification.

## Proof and controls

The new leaf imports the existing `GridCircuitDepthLowerBound` API. Its unitary layers, positional disjointness, sequential executor, and tensor input are reused unchanged. Existing actual-vector entropy bounds allow at most `2 log q` per crossing gate. The maximal-state entropy is `2 n² log q`, and the half-grid boundary contains `2n` edges. Since `q ≥ 2` makes `log q` strictly positive, cancellation yields the same geometric lower bounds as in the qubit case. The two concrete helpers take the `NeZero q` instance needed to elaborate `maximalCutState`; the existential exports construct that instance from `q ≥ 2` internally.

Exports:

- `crossingCount_ge_of_prepares_maximalCut_qudit`.
- `depth_ge_of_prepares_maximalCut_qudit`.
- `exists_halfGrid_qudit_state_requiring_linear_depth`.
- `exists_qudit_state_not_preparable_in_depth`.

The depth-bound obstruction chooses `n = 2D + 1`. Any purported exact preparation with at most `D` layers would then require `2D + 1 ≤ 2D`. This conclusion is derived from the actual preparation equality, without assuming an entropy or complexity bound as a premise.

Inline controls retain the qubit conclusion, instantiate a six-by-six qutrit state of entropy `18 log 3` requiring at least two layers, rule out depth-zero tensor preparation for a qutrit state, and establish the zero-entropy `q = 1` endpoint where positive-logarithm cancellation is unavailable.

## Validation and review

Final source SHA256: `224e82b7687d7efdb8f796c2958de428ac476d25d0293530ed7de38d87f2e2e8`.

The targeted command `LAKE_NO_EMIT=1 LAKE_QUIET=1 bash scripts/lake-build.sh PhysProof.Targets.GridQuditCircuitDepth`, run with explicit worker identity and no session environment, returned exit zero: `Build completed successfully (18334 jobs).` The leaf compiled in 11 seconds with no own diagnostics. All four exported declarations passed `assert_pure_kernel`; the fixed-depth obstruction prints exactly `propext`, `Classical.choice`, and `Quot.sound`.

Both builds passed. The first took 12 seconds for the leaf. Independent review requested one title change to distinguish a dimension-independent lower bound from an equality claim about optimal preparation depth; the final build checks that corrected source. Every compiled source version is retained with its full log. There were no failed builds or new admissions.

The independent Codex reviewer and parent coordinator both returned PASS bound to the final source hash. Their checks and evidence limits are in `validation.json`. This is a targeted incremental local build and independent source review, not independent clean replay, external-kernel verification, full integration or publication. Inherited dependency warnings remain visible in the logs.

## Ownership and limits

The worktree begins at fetched `origin/main` commit `446410fe901071f1c68048c31e922e8ce52f6a1c`, which already contains the reviewed qubit depth result and its prerequisites. Only `PhysProof/Targets/GridQuditCircuitDepth.lean` and this claimed META directory are authored here. Existing source, root imports, and canonical lifecycle files are unchanged.

The parent seeded a private cache from the stable prior depth worktree under a shared lock and ran `setup-worktree.sh`. Independent inode samples differ from the seed, and `.lake` is not a symlink. Cache provenance, pinned dependencies, and hashes of unchanged previously read routed manuals are recorded in `provenance.json`.

The result is a necessity for exact preparation, not a preparing-circuit existence or synthesis theorem. The inherited listed order defines layer execution; equivalence to another schedule is not proved here. There is no approximate-preparation, Hamiltonian, ground-state, or gap assertion. `UniformAreaLaw` is untouched.

## Authored reflection

The dimension cancels because it increases both the target entanglement and the amount one crossing gate can create by the same logarithmic factor. This makes the lower bound a statement about the grid cut and finite layer count. The explicit `4D + 2` witness turns that cancellation into a directly usable obstruction for any proposed constant depth.
