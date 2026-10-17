# TheoPhysEval kernel replay method and trust boundary

GPT-6-Astra used the existing Lean 4.30.0-rc1 toolchain's `leanchecker`, following
the locally pinned lean4checker README's documented replacement. The legacy
helper checkout matches repository pin
`91a7f0e8e9dffe927089f5a6edcfeeb8a0e07709`; only its toolchain file is adjusted
to the PhysProof toolchain, as the project procedure expects. Its executable
was not used for the recorded replay. No executable was downloaded.

This is a separate replay process using Lean's own kernel, not an independent
kernel implementation. Both the helper README and `LeanChecker.lean` say it
is not an external verifier. `lean4lean` was absent from PATH and from the
local `.lake/lean4lean` candidate; no broader claim about the whole machine is
made. The definitive outcome is recorded separately in `kernel-replay-receipt.json`.

## Source inspected

The built-in checker source is
`src/lean/LeanChecker.lean` in the installed toolchain. Its
`replayFromFresh` imports the named module and passes the resulting constant
map to `mkEmptyEnvironment.replay`. `Lean/Environment.lean:2373` defaults to
private-level module data and trust level zero;
`withImportModules` disables environment-extension loading. Private proof
bodies therefore participate, while tactic/environment initializers are not
rerun to recreate the environment being checked.

`Lean/Replay.lean` sends definitions, theorem statements and bodies, opaque
declarations, axioms and inductive declarations through the kernel. It checks
constructors and recursors against the kernel-generated versions. Unsafe and
partial constants are excluded by the replay implementation. Axiom
declarations remain axioms; replay does not prove them true or show that every
imported declaration is free of admitted assumptions. The module's paired
`assert_no_sorry` and `assert_pure_kernel` guards and printed standard-axiom
closures are a separate evidence layer recorded by the prior build receipts.

The narrower mode without `--fresh` replays only the target module's new
declarations into its already imported environment. It must not be reported
as a replay of the complete imported declaration closure. Both modes check
compiled artifacts rather than independently reconstructing a proof from its
informal physical statement.

## Input identity and execution controls

The module was refreshed through the required wrapper with `LAKE_NO_EMIT=1`.
Its last source edit remains commit
`1c36d531d216d4552493e689cad840f7de4e08fc`; the verification checkout was
`e406a6acf90521d720c70c37b23d5b4999ed1713`. No theorem or statement was edited.
All ten package revisions matched `lake-manifest.json`. Package roots and
their build roots were not symlinks and used the worker's private COW cache.

`snapshot_replay_inputs.py` content-hashes all `.olean`, `.olean.server` and
`.olean.private` artifacts on the resolved Lean search path, plus the checker,
its shared libraries, relevant implementation source and tracked project Lean
and build inputs. The inventory deliberately overcovers the target imports.
Its 32,467 artifact parts total 7,546,531,224 bytes. That is an input-inventory
count, not a count of modules or declarations verified by the checker.
The replay receipt compares before and after inventories and fails closed
on an input change.

The replay used one Lean thread, a 900-second bound with a 30-second kill
fallback, and the private checkout's build/replay locks. No competing Lean
process was observed at its launch. Other worktrees started builds afterward;
these do not share the worker's writable artifact paths. The sampled process
and memory observations are retained. This targeted replay stayed far smaller
than the old whole-project replay's documented memory cost. There is no claim
that the local locks exclude all writers or processes on the host.

`resource.getrusage(RUSAGE_CHILDREN)` records child-process resource usage.
Its maximum RSS field is a high-water maximum, not a sum of all simultaneous
resident memory. The machine is not a hermetic execution environment; normal
system libraries and hardware remain part of the trusted computing base.

## Preserved setup interruptions

An initial `lake env leanchecker --help` probe was stopped with SIGTERM
(exit 143). This CLI does not have a help branch: unknown flag strings are
ignored, so a missing module argument selects the default project. No
completed verification is attributed to this probe.

The first instrumented fresh-replay launch exited 69 before starting the
checker because `/usr/bin/time` was absent. The corrected invocation uses
Python resource accounting. Its failed log and command record are retained;
no system package was installed to repair the instrumentation.
