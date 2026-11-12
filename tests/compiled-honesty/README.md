# Compiled honesty controls

These are isolated fixture inputs, never imports of `PhysProof.lean`. The runner
copies the exact production `AssertPureKernel.lean` and build wrapper into small
private packages with the pinned Lean toolchain, no Mathlib or project build cache.
It retains every command, exit code, diagnostic log and source hash.

Run `python3 scripts/compiled-honesty-check.py --output <new-directory>` or opt in
through `python3 scripts/test-honesty-detectors.py --compiled --compiled-output
<new-directory>`. The existing fast source-scanner corpus remains separate.

The sorry, hidden custom axiom and native-evaluation cases must fail specifically
at the real guard, with the offending dependency named. Syntax errors, timeouts
and arbitrary nonzero exits cannot satisfy those tests. Clean theorem reuse and
private helpers must pass.

Conditional tuple construction and `False.elim` must pass the kernel guard. Their
explicit contracts retain conditional/impossible-premise labels and require
semantic review; the suite does not pretend that a pure axiom closure establishes
useful premises. Three compiled mutations change a type, change a referenced
definition while keeping the theorem type fixed, and remove a required exact-name
companion. Their kernel builds pass; the declaration-contract layer detects them.
The last case is a contract violation, while structural changes demand review.

Four trust controls test the instruments behind the guard rather than the
guard. `KernelBypass.lean` adds a theorem under `debug.skipKernelTC`: its build
and its `assert_pure_kernel` pass, and the real `envcheck.sh` replay must
reject it with the kernel's message, while a clean package must replay CLEAN.
A copy of the replay adapter mutated to skip its last module must be refused
on its acknowledgements. Each replay control runs with `ENVCHECK_WORKERS=1` and
`2`, so both adapter loops are exercised, and checks the worker count its
coverage receipt reports. `TableDrop.lean` and `TableDropUse.lean` plant
structures whose field types reach `sorry` or a test axiom; Lean's stored
axiom tables drop some of them in an importer (leanprover/lean4#15226; on rc2,
`s11`, `s17` and `s22`). The census's table-free cross-check must catch every
planted drop and refuse for that reason alone, and at least one drop must be
reproduced, so the control fails instead of passing vacuously on a toolchain
that no longer drops.

The exporter imports compiler metadata at private visibility; it is not another
kernel checker. The structural SHA-256 comparison preserves binder info and
universe identity but does not prove logical equivalence or scientific truth.

## Routine declaration review

The selected theorem contracts are `verification/proof-contracts.json`. Export
their owning-module closure with:

```
python3 scripts/proof-declaration-audit.py export --contracts verification/proof-contracts.json --output <new-directory>
```

Add `--all-modules` to cover every production source module, including orphans,
with every declaration kind and private/generated name retained. This invokes
the wrapper before extraction and can be expensive; coordinate the shared build
lock. A selected export is never labeled whole-project coverage.

Each output contains a raw expression-DAG export, a structural `snapshot.json`,
a `report.json` and exact command/log receipts. Existing directories are refused
to preserve failed attempts. `--baseline <snapshot.json>` compares against a
previous snapshot of the same scope. The `compare` subcommand accepts
`--snapshot`, `--baseline`, `--contracts` and `--output` for offline comparison.
Offline comparison does not establish current source/artifact freshness.

Exit codes are 0 for structural contract-policy satisfaction, 1 for a contract
violation, 2 for incomplete/unknown evidence, and 3 for required review. An initial
snapshot has no approved baseline and therefore requires review. Even a 0 means
no automatic human or scientific approval: publication must check a separate
explicit review attestation. Public changes outside the selected contracts remain
in `comparison.public_review_candidates`; a baseline cannot hide them.

The source/artifact binding inventories actual dependency source, compiled cache
and installed Lean runtime bytes before and after extraction. It does not prove
those cache bytes were compiled from those sources. `verify-kernels.py` supplies
the separate fresh selected-closure rebuild and six-checker gate. The all-project
snapshot and strict selected theorem certificate are distinct evidence scopes.
