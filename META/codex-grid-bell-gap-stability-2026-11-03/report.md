# A quantitative gap excludes nearby opposite-corner Bell states

For an exact normalized eigenvector Psi of an actual two-by-two grid-local Hamiltonian H, the full-system gap with Delta > 0 forces ordinary vector-norm distance from the fixed opposite-corner Bell target Omega to be at least `Delta / (2 * opNorm H + Delta)`. Four onsite and four forward-edge terms, each of norm at most J, give the explicit bound `Delta / (16 * J + Delta)`. Nonnegativity of J follows from an actual onsite bound; it is not added as an assumption.

The proof starts from a general expectation estimate for any grid operator and two normalized vectors: absolute variation of real expectation is at most `2 * opNorm H * distance`. Hermiticity is unnecessary for that estimate. The fixed normalized Bell-minus partner Xi is orthogonal to Omega, so its overlap with Psi is at most the distance d. Locality makes its energy equal to Omega's energy. Evaluating FullSystemGap at Xi gives `Delta * (1 - d^2) <= 2 * opNorm H * d`. The cases d <= 1 and d >= 1 yield the undivided inequality `Delta <= (2 * opNorm H + Delta) * d`, valid for Delta >= 0. Only the divided bounds require Delta > 0.

Uniform separation requires a fixed positive gap and bounded local/global operator norm. The theorem uses an exact eigen-equation and ordinary vector distance for the supplied phase representatives. It does not treat eigenvector residual error, prove an optimal constant, establish a dimension-uniform family, or prove/refute a gapped area law. No prior theorem or target predicate was changed.

## Exact source and dependency

- Author: Codex Bell stability worker, unassigned investigation with no borrowed session.
- Branch: `codex/grid-bell-gap-stability-2026-11-03`.
- Exact signed/submitted predecessor: `901538b2610f02028997f0e48fe2f0336381516d`, task `codex-grid-bell-gap-2026-11-03`; this supplies the actual orthogonal partner and local-energy identity.
- Signed source commit: `dca0aeca4c352e925dba1162a2adecdf46f91892` (signature G, normal hooks).
- Source SHA256: `27915e1e2169e2124ecb1380da3566b5f89b2c6ba3f812663550454a1a0d7979`.
- Owned source: `PhysProof/Physics/Quantum/GridBellGapStability.lean`; evidence remains in this META directory.

## Concrete controls and validation

At J=2 and Delta=1 the bound specializes to `1/33`. The existing actual adjacent Bell state with its local dressed unique-ground/unit-gap Hamiltonian instantiates this positive-gap conclusion. An actual zero Hamiltonian with Delta=0 and Psi=Omega instantiates the undivided theorem at distance zero, checking the endpoint excluded by strict division.

The final wrapper passed 18,316 jobs with 4.2 seconds for the new leaf, zero own diagnostics, seven named-export pure-kernel guards and three explicit reports containing only `propext`, `Classical.choice`, and `Quot.sound`. All three invocations used `PHYSPROOF_COORDINATION_ROLE=worker`, explicit author/investigation, `LAKE_NO_EMIT=1`, and an unset session. `validation.json` records the command, environment, exact source/toolchain/dependency identities and wrapper record. The build checked uncommitted bytes subsequently committed unchanged; this is source-bound targeted seeded-cache evidence, not an exact-clean-commit replay.

Attempt 1 proved all seven named exports but the complete file failed two concrete controls because `simpa` did not reduce `16*2+1` to `33`. Attempt 2 fixed those controls, then failed the zero-gap control because a `+0` was simplified in the obtained inequality but not the target. Attempt 3 normalized that target and passed. No theorem statement was weakened. All three exact source snapshots, original shell exit sidecars (1, 1, 0), and losslessly compressed logs are retained with hashes in `attempts.json`. Earlier checks of named exports did not validate the failed whole-file attempts.

Three final source-bound peer reviews passed and directly observed the final author log; their scope and limits are in `review.json`. Normal source-commit hooks passed, with only the expected advisory that this worker did not regenerate the canonical sorry catalogue. No independent compiler replay was performed by reviewers.

## Handoff boundary

Ready for parent submission. Registry handoff, named Gemini integration, canonical full build/freshness, external verification and publication are separate stages. The worker changed no root imports, main checkout, lifecycle records, mailbox, prior proof module or other worker files.
