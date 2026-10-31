# Lean 4.36 trust tooling migration

Worker: `codex/lean436-trust-audit-2026-10-23`, based on
`dd3145b01284f9eedb8b447060609db2d50f29f5`. Investigation only; no global
session/lifecycle writes, dependency pin changes, physics statement changes,
integration, strict certificate, or publication is claimed by this receipt.

Lean tested: `leanprover/lean4:v4.36.0-rc1`, upstream commit
`c9afcddf514a6772bd4d649f7cfc04eff0b9f15e`.

## Native evaluation source sites and compiled axioms

The advisory now recognizes `native_decide`, `decide +native`, literal
`decide (config := { native := true })`, and BV tactics (`bv_decide`,
`bv_decide?`, `bv_check`). Current Lean uses generated per-use axioms such as
`native._native.native_decide.ax_1_1` and `bits._native.bv_decide.ax_1_5`, rather
than a global `Lean.ofReduceBool` axiom. Explicit legacy names remain recognized
for historical/source compatibility. Generated axiom references are distinguished
from tactic call sites. The compiler scanner's literal native_decide count keeps
its existing meaning and the honest-count taxonomy is unchanged.

Source-site detection is advisory: it cannot establish actual transitive axiom
closure. In particular, BV preprocessing can solve a goal before native checking.
The first simple BV fixture demonstrated precisely that case; its failed positive
axiom assertion is retained in `native-fixture-build-attempt1.log`. The final
carry-identity fixture exercises native BV checking. `native-fixture-build.log`
records the generated names for native_decide, aliases/config, BV, and transitive
use, with a plain `decide` theorem depending on no axioms.

## Bundled project replay

The pinned legacy helper `91a7f0e8e9dffe927089f5a6edcfeeb8a0e07709` declares Lean
4.29.0-rc8 and fails to build with 4.36: `addDeclCore` now takes another `USize`
argument. This was tested in a private detached clone; `legacy-checker-build.log`
records exit 1. The old helper remains the fallback for toolchains without the
bundled checker. The 4.36 path does not install or require the deprecated helper.

The shipped checker CLI ignores unknown flags, including `--num-workers`, and
its namespace mode starts a task per matching module. Its `--fresh` path checks
the complete dependency closure and timed out in an exploratory 120-second run.
That attempt is retained and is not a successful replay.

`scripts/EnvcheckCoverage.lean` instead imports the shipped `LeanChecker` module
and invokes its exported `replayFromImports` sequentially for exact module names.
This preserves project-declaration replay against trusted imported environments.
It is not strict multi-kernel certification and it permits project/native axioms.
The implementation is the bundled library, not a locally copied kernel/checker.
The adapter was built through the project's build wrapper and its shipped IR was
exercised at runtime.

The wrapper enumerates compiled `PhysProof` plus every `PhysProof.*` module,
including modules not imported by the root. Every source module must have an
artifact; source-newer-than-artifact fails conservatively. Compiled import headers
include public/server/private parts and must match the exact artifact census and
paths. Missing, duplicate, shadowed, malformed, or incomplete results fail closed.
Module-list bytes are hashed and checked before/after both helper invocations.
Replay acknowledgements must exactly match the selected census. Unknown wrapper
flags now fail explicitly. Bundled replay uses one worker regardless of the legacy
worker-pool setting, bounding the separate imported-environment load.

`.lake/envcheck-coverage.json` records the selected modules, import edges,
completed modules, actions, worker count, module-list hash, checker path/hash,
adapter path/hash, input fingerprint and the explicit imports-trusted claim.
The stable fixture's receipt is copied to `bundled-runtime-coverage.json`.

The cache fingerprint includes checker/Lean binary content, runtime library
content, adapter/wrapper/source content, bundled checker/replay artifacts,
project compiled artifacts by content, and dependency/toolchain import artifacts
by metadata. Dependency metadata is a change tripwire, not cryptographic
content attestation for the complete import closure. Existing before/after
fingerprint guards reject a moving tree; timeout produces no cached verdict.
A recorded intermediate run exercised this rejection before the final stable run.
This is local operational evidence, not an exact-commit strict certificate.

## Validation

- Scanner controls: 5 tests pass; legacy detector/compiler self-tests pass.
- Existing legacy wrapper controls: 39 checks pass.
- Bundled wrapper controls: 11 tests pass, covering exact orphan coverage, cache
  invalidation, unknown flags, missing/stale modules, bad header census,
  rejection/exception, real timeout, mutation, and missing replay acknowledgements.
- Actual Lean native fixture: build exit 0, 4 jobs.
- Actual adapter fixture: build exit 0; shipped replay library executes.
- Actual bounded wrapper: exit 0, 3 modules covered (`PhysProof`, Included, Orphan).
  The fixture includes an intentional custom axiom, illustrating permissive replay.
- Actual private negative control: the deliberately malformed unused private
  theorem compiles only because the fixture explicitly disables the kernel check;
  replay rejects it with exit 1 and a kernel type mismatch. This fixture stays
  outside the PhysProof namespace and normal project library.
- Python byte compilation, Bash syntax, and source-file `git diff --check` pass.
  Raw preserved replay logs have trailing blank lines reported by the full-tree
  whitespace check; their bytes are retained unchanged as execution evidence.

All Lean builds used the absolute worker `scripts/lake-build.sh`, private fixture
or helper directories, `LAKE_NO_EMIT=1`, `LAKE_QUIET=1`, and two Lean threads.
No full migrated PhysProof replay or strict six-kernel export was run in this
worker. Integrator validation remains necessary after the migration builds.
See `validation.json` for exact source/log hashes and reproducible commands.
