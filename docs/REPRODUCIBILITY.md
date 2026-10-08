# Verify a public checkout

PhysProof pins Lean in `lean-toolchain` and every Lake dependency in
`lake-manifest.json`. The replay helper is pinned in
`scripts/lean4checker-revision` at the revision already used locally; its
toolchain file is deliberately adjusted to match PhysProof and recorded in the
receipt. The public compatibility fork is
[Lean-QuantumInfo](https://git.sr.ht/~thisness-us/Lean-QuantumInfo). Its
`physproof-lean-4.30` branch retains `c5b75059d51f59d1e4ff6107ee1e6a35f0b17773`;
the build uses that exact revision, not a floating branch. The upstream project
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
