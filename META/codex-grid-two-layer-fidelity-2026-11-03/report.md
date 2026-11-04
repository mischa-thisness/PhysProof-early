# Phase-insensitive gap bounds for the actual two-layer output

The two new leaves prove a squared-overlap bound for normalized exact eigenvectors of a Hermitian operator when the target has a genuine normalized orthogonal partner of equal energy. The generic undivided theorem is

`Δ * p ≤ 2 * opNorm H * (1 - p)`, where `p = ‖inner ℂ Ψ Ω‖²` and `Δ ≥ 0`.

For `Δ > 0`, this gives `Δ / (2 * opNorm H + Δ) ≤ 1 - p`. The same floor bounds `‖Ψ - z • Ω‖²` for every complex scalar `z`, hence for every unit global phase. No minimization, square-root or phase-attainment theorem is assumed.

The target leaf instantiates the generic result with the actual `twoLayerOutput` and its already proved phase partner. It derives both infidelity and every-scalar squared-distance floors `Δ / (80 * J + Δ)` for normalized exact eigenvectors of actual onsite/nearest-neighbor Hamiltonians on the four-by-four qubit grid. Local Hermiticity and the existing sixteen-onsite plus twenty-four-edge operator norm bound supply the generic operator premises. No overlap, reduced-density or equal-energy hypothesis is added to the grid statements.

## Proof and scope

The generic proof derives the two-overlap estimate by projecting onto the target and applying Cauchy–Schwarz to the orthogonal partner. A separate projection onto the exact eigenvector has squared norm `1 - p`. Hermitian symmetry cancels both eigenvector cross terms in its energy; the eigenvector equation bounds the real eigenvalue in absolute value by the operator norm. Applying the actual full-system gap to the orthogonal partner then yields the undivided estimate. Positive gap justifies division. The every-scalar consequence follows from the real-part norm bound and a nonnegative square.

These results concern normalized **exact eigenvectors**, a fixed finite grid, and explicit gap and norm parameters. They do not estimate an eigenvector residual, prove trace-distance or entropy continuity, assert an optimal constant, or prove a dimension-uniform or general gapped area law. The existing ordinary-distance stability leaves and all predecessor sources remain unchanged.

The concrete controls use actual product Hamiltonians with `J = 1` and gap lower bound one. The zero configuration has squared overlap `1/256`, while a configuration flipped only at site `(0,0)` has zero overlap because it violates the `(0,0)`–`(0,2)` pairing constraint. Both instantiate the `1/81` infidelity floor. An actual product ground state instantiates the squared-distance floor for arbitrary complex scalars. The actual zero local Hamiltonian at gap zero permits overlap one and instantiates the undivided theorem.

## Ownership and dependency

- Task: `codex-grid-two-layer-fidelity-2026-11-03`.
- Owner: `Codex two layer fidelity worker`.
- Branch: `codex/grid-two-layer-fidelity-2026-11-03`.
- Exact reviewed dependency/base: `216e262d4940445c8f8194961ed3d36fe0deb8ad`, task `codex-grid-two-layer-stability-2026-11-03`.
- The predecessor provides the actual circuit target, proved partner and local equal-energy identity, and the `40 * J` norm bound. This is a reviewed dependency base, not fresh unrelated work.
- Owned source: `PhysProof/Physics/Quantum/GridOrthogonalGapFidelity.lean` and `PhysProof/Targets/GridTwoLayerGapFidelity.lean`, plus this task's META directory.
- The parent acquired the exact claim, prepared the private worktree and cache, and handles worker mailbox coordination and registry submission. The named Gemini integrator owns canonical integration and publication.

All twelve routed manuals were verified byte-identical to the versions already read during this continuous worker session. The reading and dependency hashes are in `imports-and-reading.json`. The parent's safe setup receipt is in `setup.json`; no claim token is retained here.

## Validation

The final combined targeted wrapper, attempt 7, returned actual exit code 0 and completed 18,362 jobs. The final target compiled in 12 seconds. The unchanged generic source compiled successfully in attempt 6 in 4.6 seconds and was replayed in the final combined build. Attempt 6 was still a failed package because its concrete target control did not elaborate; it is not represented as a successful two-leaf build.

The final package has six public theorem exports and six transitive `assert_pure_kernel` guards. All three explicit axiom reports contain only `propext`, `Classical.choice` and `Quot.sound`. The final own leaves produced no warnings or errors. All attempts used the ordinary project 500,000-heartbeat budget without source overrides or disabled checks.

Final source SHA256:

- Physics: `2c41e4ee752cd6c342b2ed616a24ed4b8d2f6711f3a6fb6f102aa7751069f509`.
- Target: `f33eb911fec6eb0d95507ec5b749f850c8b0794e48ab6c25f9b853dcb6113886`.
- Final raw log: `cd5de8fb27a6ba41bc4f1b0de11152a761fec22029b959074c0e77cc82f717b8`.

All seven exact source pairs, full logs and actual return codes are retained. Attempts 1–5 failed in generic elaboration or cast normalization; attempt 6 compiled the generic leaf and public exports but failed one concrete target control; attempt 7 passed everything. These changes preserve every public statement. `attempts.json` records each boundary and lossless log transport hashes; `validation.json` records the exact command and final evidence. The plain `build-final-target.log` is only an excerpt, not a replacement for the complete log.

The evidence is an author targeted incremental build in a private reflink-seeded cache, with independent source review and review of the author's build logs. Historical cached dependency diagnostics can retain seed-tree paths. This is not independent clean replay, a full canonical integration build, external-kernel verification, deployment or public readback. Worker submission by the parent and canonical integration and publication by the named Gemini integrator remain separate stages.

The signed source commit is `83e174e207b9ceed8a5bf2786caca2e36ae1797c` (signature status `G`). Normal source-commit hooks passed; the existing generated-catalogue drift warning is preserved in `source-commit-hook.log` without modifying the catalogue or bypassing checks.
