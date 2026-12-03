# Verify a public checkout

PhysProof pins Lean in `lean-toolchain` and every Lake dependency in
`lake-manifest.json`. On toolchains that bundle `leanchecker`, the receipt
records that binary's path and SHA-256. Older toolchains use the helper pinned
in `scripts/lean4checker-revision`, with its toolchain adjustment recorded.
The public compatibility fork is
[Lean-QuantumInfo](https://git.sr.ht/~thisness-us/Lean-QuantumInfo); the build
uses its exact manifest revision, not a floating branch. Each pinned revision is
kept reachable on a stable fork branch (`physproof-lean-4.36` for the current
pin, `physproof-lean-4.30` for the previous one). The upstream project
is [Timeroot/Lean-QuantumInfo](https://github.com/Timeroot/Lean-QuantumInfo).

On Linux, install Git, elan, make, C/C++ compilers, curl, zstd, ripgrep, Python
3.11 or later, Node.js 22 or later (`.nvmrc`) with npm, and Chromium. The Python
packages the scripts import are declared in `pyproject.toml` (core: psutil,
PyYAML, jsonschema; extras `numeric`, `atlas` and `lint`); install them with
`uv pip install -r pyproject.toml`, or with pip from the hash-locked
`requirements/ci.txt` (`pip install --require-hashes -r requirements/ci.txt`,
the set CI installs). Lean itself is selected by the checked-in
toolchain. The GitHub Actions `ubuntu-24.04` runner image supplies the CI host
packages; their versions are not a hermetic OS lock. The receipt records actual
tool versions.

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
regression modules, refreshes the source sorry catalogue, measures the compiled
census, and classifies the catalogue. It then runs `make integrity`, maintenance
and proof-evidence self-tests, dashboard compilation,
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

Lean 4.36.0-rc2 provides `lake check --paranoid`. Its strict axiom policy permits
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
# Dependency source checkouts must already match lake-manifest.json.
# Existing compiled artifacts are ignored by this selected verification.
python3 scripts/verify-kernels.py --manifest selected-theorems.json \
  --output ../selected-kernel-receipt

# Or request the same separate receipt during clean-checkout verification.
python3 scripts/verify-checkout.py --output ../verification-COMMIT \
  --kernel-manifest selected-theorems.json

# Allow six hours per selected-verifier subprocess for a larger cold rebuild.
python3 scripts/verify-checkout.py --output ../verification-COMMIT-long \
  --kernel-manifest selected-theorems.json --kernel-timeout 21600
```

Linux, bubblewrap, working user/PID/network namespaces and all bundled checker
binaries are required. An unavailable sandbox fails the run; there is no
unsandboxed fallback. The runner holds `.lake-build.lock` with a bounded wait,
copies the recorded source files and exact clean dependency sources into a fresh
`rebuild/` directory, and invokes `lake-build.sh --offline --no-cache` there.
Project and dependency `.lake` trees, compiled configuration, `.olean` files,
cache trace/hash sidecars and downloaded caches are never copied. Tracked
historical compiled artifacts (for example, old `.olean` evidence under `META`)
are omitted from the private tree and individually recorded with their original
hashes; the originals still participate in the unchanged-input check. Other
tracked inputs, including ProofWidgets JavaScript and its tracked trace, remain
part of the copied source snapshot. A build that genuinely needs an omitted
precompiled artifact must fail rather than silently importing it. Lake receives a
recorded `--packages` mapping from each verified pinned revision to its copied
source directory, so it does not need copied Git metadata or network access.
The original manifest bytes are preserved. The sandbox disables
network access and the artifact cache, gives the build two Lean threads by default, mounts
source files read-only and permits writes to fresh `.lake` directories. One
reviewed exception is ProofWidgets revision
`16259c0d07d61ee37d999d05b5cf96338b8daa11`'s
`widget/package-lock.json.hash`: Lake computes this adjacent hash even when the
tracked lockfile and its tracked trace are current. The runner creates an empty
hash file and makes only that file writable during rebuilding. Its parent,
lockfile and trace stay read-only; no previous hash is reused. A changed pin,
source/hash collision or symlink path fails closed. The receipt records the
mapping, source/trace hashes, initial empty hash and generated hash. The hash
becomes read-only for export and must remain unchanged afterward. Tracked trace
logs can replay historical npm output; that output alone does not show npm ran
in this verification. A stale trace requiring a source rewrite still fails.
This rebuilds the selected modules' complete import closure, which can be much
larger than the named theorem closure. Mathlib-heavy selections can take a long
time; a timeout fails instead of falling back to cached artifacts.

The exporter reads only this newly built tree. Lake's own sandbox checks the
saved export. Advisory build-telemetry write failures remain in the log; the
wrapper preserves the actual build exit code. This run does not update the
ordinary environment-replay cache or the dashboard's whole-build status.

The new output directory must be outside the checked checkout. It retains the
NDJSON, theorem records with exact type-expression references, manifest, source
commit/tree and file hashes, dependency revisions, proof-artifact hashes,
checker binary hashes, installed toolchain binary/runtime/library hashes, logs,
resource settings and build duration. The `rebuild/` tree is retained for local
inspection and may be excluded from evidence archives to limit their size. Input or export mutation, a missing
theorem, a timeout, or missing acceptance from any checker fails the receipt.
The export's Lean version and commit must match the pinned toolchain, and the
receipt also records the verification runner's hash.
Default runs require a clean checkout. `--allow-dirty` explicitly produces a
working-tree snapshot receipt with `commit_bound: false`; it cannot certify the
recorded commit's bytes. `--timeout` bounds each subprocess (default 7200 seconds)
and `--lock-timeout` bounds the build-lock wait. `--threads` accepts a positive
Lean thread count, defaults to 2, and records the requested value in the receipt.
The checkout runner forwards `--kernel-timeout` explicitly as the selected
verifier's `--timeout` and records the requested and effective values. Its
default remains 7200 seconds; an explicit value must be positive and finite
and requires `--kernel-manifest`. Invalid values fail before output creation
or verification work. This budget applies separately to the private rebuild,
export and checker subprocesses, not to the entire checkout run or the other
evidence phases. Allow enough time in the enclosing job for all phases. A
larger budget preserves the same selected roots, six required checkers and
cache isolation; it does not guarantee completion or admit a failed receipt.

This establishes acceptance of the retained selected closures after a fresh
rebuild of their selected module import closure. It trusts the installed Lean
compiler, runtime and precompiled standard library, the recorded source-controlled
build logic and exporter, and the host sandbox implementation. It does not rebuild
the Lean bootstrap, prove the truth of physical assumptions, or cover omitted
theorems. A standalone `lake check --from-export` says nothing about the source
checkout by itself. Kernel consistency proofs also retain their documented
set-theoretic and implementation trust assumptions.

Receipts with `schema_version: 1` used `--no-build --rehash` and unchanged source
and artifact snapshots. That procedure can accept a replacement compiled theorem
while the original source remains unchanged: it establishes exported proof-term
acceptance, but is insufficient for source correspondence. Use schema version 2's
fresh private rebuild for source-linked certification; old receipts must not be
upgraded merely by relabeling them.

`.github/workflows/verify-evidence.yml` defines the hosted clean-checkout
verification job; it calls `scripts/ci-proof-evidence.sh`, which runs
`verify-checkout.py` with `--kernel-manifest` (requesting this separate selected
receipt) and `--proof-evidence`. Hosted workers must provide bubblewrap and the
required namespaces; a host that disallows them will fail closed. The job runs
on the pushed revision of the GitHub repository, either started by hand
(workflow_dispatch) or nightly when the repository variable
`PHYSPROOF_NIGHTLY_EVIDENCE` is `true`; it is not a merge gate. Inspect the
receipt's commit and selected manifest before accepting a job. The bundle
(`verification.tar.gz`) is uploaded as a workflow artifact for 90 days, for
failed attempts as well as prepared ones. The proof-evidence preparation job
described below may succeed for artifact transport while its retained receipt
still requires semantic review; that job's success is not release admission.
Archive release evidence before provider expiry. A local receipt does not
establish that a remote CI job ran or that the public dashboard was deployed.

`.github/workflows/ci.yml` is the gating CI: on every push to `main` and every
pull request (any base branch) it runs the offline test lanes without Lean and
a full `lake build` on prebuilt Mathlib oleans with a cached `.lake/build`. It
does not produce a receipt. Its lint step (`scripts/lint-ratchet.py`) runs ruff
(rules in `pyproject.toml`) and shellcheck (`.shellcheckrc`) on the Python and
shell files a change touches and fails only when a rule's finding count in a
file rises above the base revision's; run it locally on staged changes with
`python3 scripts/lint-ratchet.py`.

## Hosting history

The retired SourceHut manifest `.build.yml` targeted the pre-migration
SourceHut repository. On 2026-10-06 SourceHut accepted the verification branch
but rejected job submission with “A paid account is required to use this
feature,” so no hosted SourceHut CI success was ever claimed. After the
2026-11-28 move to GitHub the manifest was replaced by the GitHub Actions
workflows above. The same runner can still be executed locally from an
anonymous public clone.

## Prepare complete proof evidence without admitting a release

In a clean disposable clone containing the reviewed census, contracts, release
validator and compatible envcheck fingerprint API, run:

```sh
python3 -B scripts/verify-checkout.py --output ../proof-evidence-COMMIT \
  --kernel-manifest verification/selected-theorems.json --proof-evidence
```

This requires the committed selected manifest and matching claim contracts.
The ordinary replay wrapper must support `--fingerprint-json` and record its
fingerprint algorithm, actual worker count and timeout. A missing interface
fails preparation; a synthetic test wrapper cannot satisfy release acceptance.

The preparation phase exports all project declarations, runs the compiled guard
controls, measures one census and runs one forced ordinary replay. It copies the
measured census into the disposable clone for downstream catalogue readers.
The subsequent integrity replay may reuse its fingerprint-matching cache; it is
not a second forced replay. The six-checker selected export remains separate.
All offline proof-evidence tests are invoked directly by the checkout runner;
its execution does not depend on the Makefile test target being adopted first.
Nested make execution discards inherited MAKEFLAGS, MFLAGS, GNUMAKEFLAGS,
MAKELEVEL and MAKEFILES, recording their prior values as runtime diagnostics.

Exit **1** means a build, tooling or evidence-generation failure. Exit **3** means
the requested evidence was prepared and still requires explicit semantic review
and release admission. The declaration producer's original exit 3 remains in
`proof_evidence.steps`; it is not changed to a passing scientific verdict.
The checkout receipt's `passed` field describes build/tooling and generation
only. `overall_status=review_required` and `publication_admitted=false` remain
explicit. The runner never manufactures a review attestation.

`scripts/ci-proof-evidence.sh` maps only this complete, explicitly recorded
exit-3 state to job success and adds `REVIEW_REQUIRED.txt`. Failures, unknown
states and malformed receipts stay failed jobs. The archive retains raw
selected/declaration exports and logs needed for admission, while omitting
private rebuild caches and compiled-control `.lake` directories. Before
publication, the named integrator must supply the exact-source review and
public-clone provenance and run `validate-proof-release.py --claim release`.
This CI job does not publish, approve scientific scope, or establish off-LAN
access. Keep failed and prepared attempts as distinct immutable bundles.
