# QuantumInfo Relative compatibility with Lean 4.36.0-rc1

Status: full Relative module compiled successfully; signed source commit
`e573585dd61399f7c99920372e5b790a003fb600` is public on `codex/lean436-relative`.
The public HTTPS branch readback confirms that exact SHA. Normal commit hooks
passed and Git reports signature status `G`.

Final validation: build 07 exited 0 with
`Build completed successfully (18199 jobs).` Source and configuration SHA-256
fingerprints matched before and after compilation. `build07-inputs-after.json`
also records all generated Relative olean-part hashes and the build-log hash.
Existing deprecation/linter warnings and the two existing admission warnings
remain; there are no source errors.

This worker owns only `QuantumInfo/Finite/Entropy/Relative.lean` in the isolated
`codex/lean436-relative` dependency clone. The QuantumInfo migration owner handed
it off at signed checkpoint `9ed88234ffee3f5e19d1146fdfe5645e0b8e3ce7` and kept it
frozen. To obtain repaired prerequisites, the private clone fast-forwarded to
signed checkpoint `2b9906ee0242a1bb9d83829c81b7b9cd7de8a39a`. No other QuantumInfo
source file is edited by this worker.

The patch explicitly normalizes Hermitian matrix linear maps and state coercions,
updates derivative and continuity proof applications, proves the trace identity
by cyclicity, and aligns scalar functional-calculus rewrites with Lean's current
reduction behavior. The existing nonnegative-real constructor is spelled
`NNReal.mk`, and the two heterogeneous congruence rules use `gcongr only`.
All 119 existing declaration headers, all three option lines, and both existing
admissions are preserved. The admissions remain `qRelativeEnt_joint_convexity`
and `qMutualInfo_as_qRelativeEnt`. No axioms or native-evaluation tactics are added.

Validation uses the absolute PhysProof `scripts/lake-build.sh` wrapper in the
private QuantumInfo clone, targeting the entire
`QuantumInfo.Finite.Entropy.Relative` module, with `LAKE_NO_EMIT=1`,
`LAKE_QUIET=1`, and `LEAN_NUM_THREADS=2`. The toolchain, binary hash, Mathlib
revision and exact command are recorded in `build-environment.json`.

The private cache was copied with `cp --reflink=auto -a` from completed dependency
artifacts. No writable cache symlinks or foreign source edits were used. Builds
01 and 02 failed in unrepaired prerequisite modules before Relative elaboration;
builds 03 through 06 record successive Relative proof diagnostics. Their logs are
retained. Build receipts are local compilation evidence, and do not establish
strict multi-kernel certification or a sorry-free dependency closure.

The root upgrade coordinator and QuantumInfo migration owner receive the exact
signed public source commit for integration. The PhysProof evidence commit is
separate from that dependency source commit. No main-branch integration,
lifecycle operation, dashboard regeneration or deployment is performed here.
