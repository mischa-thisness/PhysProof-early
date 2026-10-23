# Picard and thermostat compatibility port

The two owned modules compile under Lean 4.36.0-rc1 with the root upgrade
worker's dependency pins. Their existing scientific statements, inline examples,
`assert_no_sorry` checks and `assert_pure_kernel` checks are preserved. This is
a compatibility port, not new mathematics or a benchmark rerun.

Changes in `HorizontalLiftPicard.lean` and `TheoPhysEvalGPT6Test.lean`:

- Import `Mathlib.Analysis.ODE.ExistUnique`, where Mathlib now exposes the
  differential-form Picard and ODE uniqueness results.
- Import `Mathlib.Analysis.Calculus.Deriv.Inv` directly for derivative quotient
  and inverse lemmas in the thermostat module.
- Discharge pointwise function equalities and definitional instance equalities
  explicitly when transporting derivative proofs.
- Use `(A t).lipschitzWith.neg` for the negated linear field.

The first local build compiled the thermostat module and exposed three remaining
conversion/Lipschitz issues in the horizontal-lift module. Those were corrected;
`build02.log` records a successful targeted wrapper build of both modules,
7,063 jobs. Existing warnings remain visible. Textual declaration-header
comparison with the predecessor found no statement changes. The complete
project build remains the upgrade integrator's responsibility.

A real selected export of
`PhysProof.TheoPhysEvalGPT6.a3a_exact_answer` passed all six bundled checkers and
the strict three-standard-axiom policy. The runner's unchanged-source,
artifact, dependency and binary checks also passed. This ran with
`--allow-dirty` because the upgrade pins and port changes were local; its receipt
explicitly has `commit_bound: false`. It is preliminary selected-closure test
evidence, not certification of a final integrated commit. The compressed
`selected-kernel-receipt.tar.gz` preserves its exact export, receipt, logs and
manifest; `validation.json` records hashes.

This task starts at signed tooling submission
`a2d1b58e8c669000c7bcf9ee841db64d9f157cf4` in the same isolated worker checkout.
It uses a private reflink copy of the upgrade dependencies and artifacts.
The tested pin files are preserved here as evidence, then restored before
commit because their authoritative changes belong to the root upgrade worker.
No lifecycle, main-branch integration, dashboard deployment or publication ran.

For final integration, combine the source changes with the root-owned 4.36
toolchain/dependency commits, build the combined checkout and obtain a new
commit-bound receipt for any selected theorem claims being published.
