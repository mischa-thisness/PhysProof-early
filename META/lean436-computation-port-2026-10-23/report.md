# Lean 4.36 computation compatibility

Worker `codex/lean436-trust-audit-2026-10-23`; base
`de16dac79e3876c1a6b91b47fc38c55fcdfcf0ad`. The 14 claimed computation modules
now build together with Lean/Mathlib 4.36.0-rc1. Their existing 153
`assert_pure_kernel`/`assert_no_sorry` command lines are byte-for-byte preserved.
Definitions, theorem statements, encodings, machine programs and runtime bounds
are preserved; changes are proof elaboration compatibility and one explicit
Mathlib import. No admissions or native-evaluation tactics were added.

The changes make bundled machine component types locally visible to implicit
matching, use `erw` for semireducible dependent types where needed, state list
and Boolean reductions explicitly, and replace fragile `convert` calls on traces
with proved equalities of the existing step counts. Finite-set counting uses
explicit Finset extensionality/membership. Rational code validity names its
actual decidability instance. RecursiveEnumeration now directly imports
`Mathlib.Computability.RE`, which supplies `REPred`.

Final command: `build07-command.json`. `build07-all14.log` ends with
`Build completed successfully (6607 jobs).`; the wrapper exit sidecar is 0.
All 14 requested modules are in that command. Earlier failures and the diagnostic
iterations are retained in build01 through build06, including a cleanup attempt
that showed the local `FinTM2.Cfg` transparency attribute is needed by PairSplit.
The final source-file whitespace check passes. Existing style/deprecation/module
system warnings are not hidden or changed by this port.

Builds used the absolute worker `scripts/lake-build.sh`, `LAKE_NO_EMIT=1`,
`LAKE_QUIET=1`, and `LEAN_NUM_THREADS=2`. Dependencies and completed project
artifacts were privately reflink-copied from the upgrade coordinator's worktree;
active `GapCorrectnessStructureNative*` and transient logs/locks were excluded.
No shared writable symlinks or canonical build/lifecycle operations were used.

The effective 4.36 toolchain/lakefile/manifest copies are retained as evidence.
Root config files are restored before commit because the coordinator owns the
upgrade pins. Consequently this worker commit is intended for integration into
the 4.36 migration; it is not a standalone upgrade of the baseline's 4.30 pins.
`validation.json` records exact source/config/log hashes and cache provenance.

This receipt establishes local targeted builds and execution of the existing
kernel assertions. It does not establish a clean full-project build, external
strict multi-kernel certification, integration, or publication. Those remain
coordinator steps.
