# Volume entanglement outgrows a fixed grid boundary coefficient

Codex grid sharpness worker, 2026-11-03. Investigation only; no session number assigned.

For every positive even square-grid side length, an actual normalized qubit state attains entropy `(log 2 / 2) * boundary²` across its half-grid cut. As the grid grows, this entropy exceeds every fixed real coefficient times the boundary. The construction proves that an entropy estimate on **all normalized states** cannot have a lattice-size-uniform linear boundary coefficient, even when the local dimension stays fixed at two.

The vectors come from pairing entire basis configurations on the two sides. No local Hamiltonian, ground-state, circuit-depth, or spectral-gap property is asserted. The existing `UniformAreaLaw` target restricts its states using such physical hypotheses; this result neither proves nor refutes that target and leaves its file unchanged.

## Exports

All names below are in `PhysProof.GridAreaLaw`.

| Export | Content |
| --- | --- |
| `exists_halfGrid_entropy_eq_half_log_boundary_sq` | For every `n > 0`, constructs a unit-norm state on the `2n × 2n` qubit grid attaining the quadratic entropy estimate. |
| `exists_even_grid_entropy_gt_linear_boundary` | For every real `C`, produces even `L ≥ 2`, a region, and a unit-norm qubit state with `C * boundary < entropy`. |
| `not_uniform_all_state_linear_entropy_bound` | Refutes a common linear-boundary coefficient for every normalized qubit state on every square grid of side at least two. |

The first theorem combines an actual reduced-state entropy calculation with an exact edge count. The counterexample theorem applies the geometric volume/boundary obstruction at `C / log 2`, then multiplies by the strictly positive `log 2`. This handles negative, zero, and positive coefficients without assuming an entropy bound or conclusion as a premise.

## Exact sources and dependencies

Source commit: `ac1d91ef189869b5ac1512a3d983d7afcf4be77e`.

Own source: `PhysProof/Targets/GridAllStateAreaObstruction.lean`.

Source SHA-256: `2c55bdd719d3076665c27212e52399acfb2215e0bef9ade02e7beee85a8cb8a5`.

The worker started from freshly fetched `origin/main` at `bb6ab8edce4fe424410d94844f24aa230dfc6e0a`. The parent explicitly authorized the following two history-preserving dependency merges so the combined theorem could consume their reviewed exact exports:

- Maximal-cut state: task `codex-grid-maximal-cut-2026-11-03`, exact pushed tip `d91e739ce21f80cb1f775202916170b9bdbec3ce`, merge `596615e000879ccbe834005dbf45ba3476e90cb1`.
- Half-grid geometry: task `codex-grid-half-cut-2026-11-03`, exact pushed tip `9a55a3eca76cec9495568085cc87b36c97d5cdab`, merge `704150badb87e71084d02e5130d2344b5b7bbfe5`.

The imported leaf files retain their reviewed bytes. Both dependency merges and the source commit have valid signatures. Only the new combined module and this task's `META` directory are owned writes.

## Validation and review

Ran the mandatory wrapper in this worker's private writable cache with session emission disabled:

```sh
LAKE_NO_EMIT=1 LAKE_QUIET=1 bash scripts/lake-build.sh PhysProof.Targets.GridAllStateAreaObstruction
```

Final result: `Build completed successfully (18332 jobs).` The new module built in 2.8 seconds with no new-module warnings or errors. All three `assert_pure_kernel` guards passed, and the three explicit `#print axioms` results contain exactly `propext`, `Classical.choice`, and `Quot.sound`. Inline controls instantiate a four-qubit positive-entropy state and a coefficient-one counterexample. The earlier successful build retained redundant tactic warnings; their cleanup is the only change before the final run, and both logs remain preserved.

Two independent Codex workers reviewed the final source hash and found no actionable issue. Their review checks cover genuine construction, normalization, quantifier order, nonvacuity, strict-inequality direction, and physical scope. Their source reviews and inspection of the author build log are recorded in [review.json](review.json); the command, hashes, input pins, dependency tips, and limits are in [validation.json](validation.json).

This is targeted local elaboration with incrementally reused dependencies. Existing dependency warnings and unrelated admissions remain in the logs. It is not a full integration build, an independent clean replay, or a bundled multi-kernel certificate. No integration or publication is claimed.

## Handoff

Submit the final worker branch with this evidence. The named integrator owns root imports, canonical reports, combined full-build checks, integration, and publication. The dependency tasks are already separately submitted; the combined branch preserves their exact tips in its ancestry. Integrate only reviewed fixed SHAs and preserve the original `GridAreaLaw.lean` target.

In plain language: a square's interior grows faster than the length of its fence. Here every basis choice on one half can be paired with a choice on the other, filling the interior-sized information capacity while the cut grows only with the fence length. Analogy confidence: 90/100. The fence analogy does not supply a physical preparation circuit or a local gapped Hamiltonian for those paired states.
