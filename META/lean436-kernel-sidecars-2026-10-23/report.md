# Fresh kernel rebuild: narrowly writable Lake source hash

The selected-theorem rebuild failed at ProofWidgets' `widgetPackageLock` because
Lean 4.36's Lake writes `widget/package-lock.json.hash` beside an otherwise
read-only, source-controlled target. The repair permits that one fresh hash file
to be written while retaining read-only source directories, offline building,
empty project/dependency build directories and all six required kernel checks.

Codex kernel sidecar worker (`/root/kernel_semantics/kernel_sidecar_fix`) authored
this bounded repair after the parent approved the design. The original tooling
claim was explicitly handed off at signed `3eb832acb31a75649c4d15cae6faa6b2e329dc0a`;
the clean handoff branch then fast-forwarded to reviewed combined dependency
`5f91241f9d0a57df30a5faef747b3d055d30cff5`. No main checkout, running Scan preview,
Lean declaration or dependency pin was edited. No session was reserved.

## Behavior and trust boundary

`SOURCE_HASH_SIDECARS` permits only `widget/package-lock.json.hash` for reviewed
ProofWidgets revision `17137fad38a2cc782ff00b323a13c3a991d085ab`. Preparation checks
the exact package directory and revision, recorded target/trace bytes, literal
relative paths without traversal or aliases, and absence of a source/hash
collision. Symlink components and later hard-linked hash files fail closed.
The file starts empty; no prior hash is copied. Only that regular file is bind
mounted writable for rebuilding. Its parent, target and trace remain read-only.
Export sees the hash read-only and a changed hash after rebuilding invalidates
the receipt. Receipts retain its mount mapping, revision, source hashes, empty
initial hash and generated hash. A new dependency pin requires explicit review.

This follows the installed Lean 4.36 `Lake/Build/Common.lean` implementation:
`buildFileAfterDep` calls `buildArtifactUnlessUpToDate`, whose current-trace branch
calls `computeArtifact` and then `fetchFileHash`. An empty hash is not a valid
`Hash.load?` result, so Lake computes the target's hash and writes the sidecar.
ProofWidgets' JS target uses `buildUnlessUpToDate`; it needs no second hash-file
exception. The tracked traces replay earlier npm output; this is not npm
execution in the verification run. A stale trace that requires rewriting source
still fails under the same read-only mounts.

## Verification

- `kernel-tests.log`: 33 tests passed, including real bubblewrap checks that
  target, trace and new sibling writes fail, the allowed hash write succeeds,
  export cannot write it, and a hash changed after rebuild fails the receipt.
  Collision, pin, missing/changed source, symlink, traversal and hardlink controls
  also passed, alongside the existing six-checker and source-mutation controls.
- `maintenance-tests.log`: 17 tests passed. Python compilation and diff checks
  passed. `validation.json` binds commands to the edited source hashes.
- `probe-proofwidgets.py` runs the actual pinned package's `widgetPackageLock`
  and `widgetJsAll` targets in two fresh private source trees, using the normal
  build wrapper, bubblewrap, offline mode and disabled artifact caches.
  The read-only control fails on the hash write; the repaired case completes
  successfully in six jobs. Both targets explicitly replay their tracked traces.
  All original and copied dependency source hashes remain unchanged.
  `proofwidgets-receipt.json` and `probe03-*.log` retain the evidence.

Probe01 and probe02 had the same expected underlying build exits, but the probe
harness initially expected the log word `Replaying`; successful verbose Lake
output says `Replayed`, and quiet output omits replay lines. Their logs are
preserved. Probe03 corrects the assertion and completes all checks. The tiny
fixture copies the normal build wrapper without the advisory build-status
telemetry helper; its missing-helper messages are retained and do not alter the
actual Lake exit, which the wrapper preserves.

These are local tooling and package-target results. They do not certify the
selected PhysProof theorem closures, rebuild Mathlib, establish a full combined
build, or claim integration/publication. The coordinator must retry selected
certification from the exact integrated tooling commit in a new output tree.

Independent review: `/root/kernel_semantics` reviewed runner SHA-256
`b9528af66b3f48188242a840e4cfc9121556e80a2eaed9896fb66adbd59c74c9`, the
source/trace read-only boundary, path/collision controls, the end-to-end mutation
regression and the actual pinned probe03 receipts. The reviewer reported no
remaining source-review blockers and kept full selected certification pending.
