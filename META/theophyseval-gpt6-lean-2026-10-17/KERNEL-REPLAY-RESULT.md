# Fresh kernel replay result

GPT-6-Astra ran the installed Lean 4.30.0-rc1 `leanchecker` on
`PhysProof.Validation.TheoPhysEvalGPT6Test` with `--fresh --verbose`.
It passed with exit code 0 on 2026-10-17 at 18:03:12 UTC, after 674.32 seconds.
The recorded maximum child-process resident set was 3,793,552 KiB.

The verified checkout was `e406a6acf90521d720c70c37b23d5b4999ed1713`.
The last Lean source edit remains
`1c36d531d216d4552493e689cad840f7de4e08fc`; this followup changes only evidence.
The module source SHA-256 is
`1608563417b0590f4e995f3034722b62c130819a6f37398c32211f2f7fdb8604`.

Both complete input snapshots are identical. They cover 2,038 tracked Lean
and build inputs, eight checker/toolchain files, and 32,467 compiled artifact
parts on the Lean search path. The compiled-artifact map SHA-256 is
`7553625a7bbc856c6f314f68f40c2b398b71fde2ab1055f0a972b1b97a8ab14b`.
The artifact inventory intentionally includes more than the target's imports;
its size is not a count of verified modules or declarations.

The fresh mode replays the imported environment's constant map into an empty
environment using Lean's own kernel. This is a separate replay process beyond
ordinary incremental compilation, but not an independently implemented kernel.
Unsafe and partial declarations are excluded by the implementation, and
axiom declarations remain axioms. The module's 38 paired no-sorry/pure-kernel
guards and six printed standard-axiom closures remain separate compilation
evidence in the prior receipts.

See [kernel-replay-receipt.json](kernel-replay-receipt.json) for the command,
timestamps, resource accounting, source identities and evidence hashes;
[KERNEL-REPLAY-METHOD.md](KERNEL-REPLAY-METHOD.md) for the implementation and
trust boundary; and [fresh-kernel-replay.log](fresh-kernel-replay.log) for the
checker output. The interrupted help probe and failed instrumentation attempt
are preserved and receive no verification credit.

No theorem, statement, root import, Lean source or build configuration changed.
The named integrator still owns combined root integration and its full build.
Replay does not establish empirical validity, an official benchmark score,
hosted CI or publication.
