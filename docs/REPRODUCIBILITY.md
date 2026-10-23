# Verify a public checkout

PhysProof pins Lean in `lean-toolchain` and every Lake dependency in
`lake-manifest.json`. On toolchains that bundle `leanchecker`, the receipt
records that binary's path and SHA-256. Older toolchains use the helper pinned
in `scripts/lean4checker-revision`, with its toolchain adjustment recorded.
The public compatibility fork is
[Lean-QuantumInfo](https://git.sr.ht/~thisness-us/Lean-QuantumInfo); the build
uses its exact manifest revision, not a floating branch. The upstream project
is [Timeroot/Lean-QuantumInfo](https://github.com/Timeroot/Lean-QuantumInfo).

On Linux, install Git, elan, make, C/C++ compilers, curl, zstd, ripgrep, Python
(with PyYAML), Node.js/npm and Chromium. Lean itself is selected by the checked-in
toolchain. SourceHut's Debian Trixie image supplies the CI host packages; their
versions are not a hermetic OS lock. The receipt records actual tool versions.

```sh
# No private-host alias, credentials, sibling checkout or existing .lake required.
GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_TERMINAL_PROMPT=0 \
  git clone https://git.sr.ht/~thisness-us/PhysProof-alpha PhysProof-check
cd PhysProof-check
git checkout --detach COMMIT_TO_VERIFY
PUPPETEER_EXECUTABLE_PATH=/usr/bin/chromium PUPPETEER_SKIP_DOWNLOAD=true \
  python3 scripts/verify-checkout.py --output ../verification-COMMIT
```

The output directory must be new and outside the checkout. Bootstrap uses fresh
Mathlib/npm/browser cache directories there. Public Mathlib binary artifacts are
permitted; their use is recorded by command logs. This is not a from-source
rebuild of Mathlib, a hermetic environment, or independent kernel replay.
`--skip-bootstrap` is available for a local rerun and explicitly records cache
reuse. Never present it as a fresh public bootstrap.

The script requires a clean checkout, runs the locked full build, both statement
regression modules, refreshes and classifies the source sorry catalogue, then runs `make integrity`,
maintenance self-tests, dashboard compilation,
syntax checks and strict browser smoke. It keeps all command exits and logs;
one failure makes the run fail. Existing integrity targets include advisory
checks, so a successful `make integrity` is not a claim of zero scientific findings.
The catalogue refresh stays in the disposable clone and is recorded among changed
inputs; it lets the kernel/source comparison include newly added open targets
without treating a stale checked-in count as current evidence.
No workflow starts sessions, deploys a dashboard or needs deployment secrets.

The receipt identifies the commit/tree, tracked input hashes, pinned and actual
dependency revisions, tool versions, command exits and any generated state changes.
A source edit during the run invalidates verification. Report snapshots are
observations, not retroactive proof that a stale report was freshly generated.
Receipts and their SHA-256 live outside the source commit to avoid self-reference.

## Selected theorem verification with the bundled kernels

Lean 4.36.0-rc1 provides `lake check --paranoid`. Its strict axiom policy permits
only `propext`, `Classical.choice` and `Quot.sound`. A full default-target export
also includes imported declarations: an import-only wrapper does not isolate a
clean theorem. PhysProof intentionally retains open statements, physical axioms
and paper admissions, so a successful build or ordinary environment replay is
not a strict whole-project acceptance claim.

`scripts/verify-kernels.py` exports explicit named theorems together with their
complete type/proof dependency closures and checks that export with every bundled
checker: `leanchecker`, `leanchecker-paranoid`, `lean4lean`, `nanoda`, `con-leche`
and `con-ron`. It has no option to omit a checker or disable the sandbox.
Selection does not discard dependencies that make a selected theorem fail.

Create a manifest with the modules to import and the exact theorem names:

```json
{
  "schema_version": 1,
  "modules": ["PhysProof.SomeModule"],
  "theorems": ["SomeNamespace.some_theorem"]
}
```

These are placeholders: choose actual declarations whose closure is ready for
strict replay. The manifest requires nonempty, duplicate-free lists of dotted
Lean identifiers; quoted identifiers are not supported. A name resolving to a
definition or axiom instead of a theorem is rejected.
Commit an in-checkout manifest before running, or keep it outside the checkout.

```sh
# Prepare selected modules through the project's build wrapper first.
LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.SomeModule
python3 scripts/verify-kernels.py --manifest selected-theorems.json \
  --output ../selected-kernel-receipt

# Or request the same separate receipt during clean-checkout verification.
python3 scripts/verify-checkout.py --output ../verification-COMMIT \
  --kernel-manifest selected-theorems.json
```

Linux, bubblewrap and all bundled checker binaries are required. The runner
holds `.lake-build.lock` across freshness, export and replay, with a bounded
wait. In the sandbox it invokes `lake-build.sh --no-build --rehash --offline`:
stale targets fail instead of being rebuilt. The exporter then runs with a
read-only checkout and no network. Lake's own sandbox checks the saved export.
The read-only freshness pass may log advisory build-telemetry write failures;
the wrapper preserves Lake's actual freshness exit code. This run does not update
the ordinary environment-replay cache or the dashboard's whole-build status.

The new output directory must be outside the checked checkout. It retains the
NDJSON, theorem records with exact type-expression references, manifest, source
commit/tree and file hashes, dependency revisions, proof-artifact hashes,
checker binary hashes, logs and exit codes. Input or export mutation, a missing
theorem, a timeout, or missing acceptance from any checker fails the receipt.
The export's Lean version and commit must match the pinned toolchain, and the
receipt also records the verification runner's hash.
Default runs require a clean checkout. `--allow-dirty` explicitly produces a
working-tree snapshot receipt with `commit_bound: false`; it cannot certify the
recorded commit's bytes. `--timeout` bounds each subprocess and `--lock-timeout`
bounds the build-lock wait.

This establishes acceptance of the retained selected closures, with source
correspondence established by Lake's rehashed freshness check and unchanged
snapshots. It does not establish a clean rebuild, the correctness of the
compiler or exporter, the truth of physical assumptions, or coverage of omitted
theorems. A standalone `lake check --from-export` says nothing about the source
checkout by itself. Kernel consistency proofs also retain their documented
set-theoretic and implementation trust assumptions.

`.build.yml` runs this same command on SourceHut pushes. The git integration
selects the pushed revision for the matching source repository. Inspect the
receipt's commit before accepting a job. Successful bundles are downloadable for
90 days under [SourceHut's artifact policy](https://man.sr.ht/builds.sr.ht/manifest.md).
Failed jobs print the receipt in the log; the service does not upload their
artifacts. Archive release evidence before provider expiry. A local receipt does
not establish that a remote CI job ran or that the public dashboard was deployed.

## Hosting status at introduction

On 2026-10-06 SourceHut accepted the verification branch but rejected job
submission with “A paid account is required to use this feature.” The manifest
is installed; no hosted CI success is claimed. The same runner can be executed
locally from an anonymous public clone. Enabling the paid service is an owner
account decision, separate from this repository change.
