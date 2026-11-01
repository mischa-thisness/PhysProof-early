# Environment replay on Lean 4.36.0-rc2: cause of the segfault and a proposed fix

**Symptom.** After the RC2 landing, `make envcheck-force` fails with `bundled replay helper failed (exit -11)`.
It fails the same way with `ulimit -s unlimited`. The clean-clone verification of f3f5a99fc stopped at
`omnibus-check` before it reached envcheck, so the 2026-10-31 integration round made the first replay attempt on RC2.

**Cause.** In Lean 4.36.0-rc2, `LeanChecker.replayFromImports` crashes when one process runs it for more than one
module. Every module replays cleanly on its own. Any two modules in one process crash, including the same module twice,
whether the calls are sequential (our adapter) or concurrent tasks (the toolchain's own `leanchecker` binary, which runs
each module with `IO.asTask`): `lake env leanchecker A B` exits 139, `lake env leanchecker A` exits 0.
`scripts/EnvcheckCoverage.lean` passes all 1,061 project modules to `replayFromImports` in one `lean` process, so it
dies on the second one. The crash is in the toolchain, not in our adapter or in any PhysProof module.

The trigger is the function's final `env.freeRegions`. `freeregions-variant.lean.txt` is a copy of the
function (without its file-existence check) with a switch. Two modules crash in `upstream` mode (the toolchain function) and in `free` mode (the copy),
and pass in `nofree` mode (the same copy without the final `env.freeRegions`). `Environment.freeRegions` requires that no live
reference to imported objects remain. Something that survives the first replay still points into the freed regions
when the second import runs. The likely origin is upstream PR #14391, which made `replay` return a kernel environment
and moved the `freeRegions` call onto the original `env`. That is unconfirmed: I did not bisect toolchains.

**The RC2 environment itself replays clean.** One process per module, with three workers and the adapter and bundled
`replayFromImports` both unchanged: all 1,061 modules exit 0 in 1,062 s. Each run returns exactly one information
envelope naming its own module, with no error or warning (`receipt.json`; harness `per-module-replay.sh.txt`).

## Proposed fix (not applied; it changes a guard, so it lands only through review)

Keep the guard exactly as strict, and change only how many modules one process replays:

1. In `scripts/envcheck.sh`'s bundled path, call the helper once per module with a one-line module list, through a
   bounded worker pool (`ENVCHECK_JOBS`, default 3). Each invocation keeps today's checks: the module-list bytes before
   and after, the shadowed-library check, and rejection of any non-information envelope. Ask Mischa before raising the
   default; it is a resource choice.
2. Aggregate the census and require that the replayed set equals the compiled module list, with every module exactly
   once. Any worker failure fails the run, and the error names the module.
3. Keep the `headers` action as one process. It does not call `replayFromImports` and works today.
4. Raise the default `ENVCHECK_TIMEOUT` (900 s) or scale it with the worker count. The full replay takes about 18 minutes
   with 3 workers.
5. Add a regression test with a two-module list that fails if both modules ever share a process. Also add a probe that
   runs the stock `leanchecker A B`, so a toolchain that fixes the bug is noticed and the workaround can be retired.

Not proposed: vendoring a `nofree` copy of `replayFromImports` into the adapter. It would replace the shipped
implementation the shadow check exists to protect, and it would leak one full imported environment per module.

Upstream: the two-module `leanchecker` reproduction above is small enough to file against leanprover/lean4. Filing is
an outward action for Mischa to approve.
